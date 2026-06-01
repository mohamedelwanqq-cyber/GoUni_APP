/**
 * حذف كل حسابات الطلاب (Auth + Firestore) والبدء من جديد.
 * يحتفظ بحسابات الأدمن فقط (role === 'admin' في users).
 *
 * Usage (from functions/):
 *   node scripts/reset_students.js --dry-run
 *   node scripts/reset_students.js --confirm
 *
 * احتفظ بإيميلات إضافية (مثلاً أدمن):
 *   node scripts/reset_students.js --confirm --keep=admin@gouni.com,other@mail.com
 */
const path = require("path");
const fs = require("fs");
const { initializeApp, cert, getApps } = require("firebase-admin/app");
const { getFirestore, FieldValue } = require("firebase-admin/firestore");
const { getAuth } = require("firebase-admin/auth");

function init() {
  if (getApps().length > 0) return;
  const keyPath =
    process.env.GOOGLE_APPLICATION_CREDENTIALS ||
    path.join(__dirname, "..", "service-account.json");
  if (fs.existsSync(keyPath)) {
    initializeApp({ credential: cert(JSON.parse(fs.readFileSync(keyPath, "utf8"))) });
  } else {
    initializeApp();
  }
}

async function deleteByQuery(db, query, label, dryRun) {
  let total = 0;
  // eslint-disable-next-line no-constant-condition
  while (true) {
    const snap = await query.limit(400).get();
    if (snap.empty) break;
    total += snap.size;
    if (!dryRun) {
      const batch = db.batch();
      snap.docs.forEach((d) => batch.delete(d.ref));
      await batch.commit();
    }
  }
  if (total > 0) console.log(`  ${label}: ${total}`);
  return total;
}

async function deleteStudentData(db, uid, dryRun) {
  const collections = [
    ["applications", "studentId"],
    ["documents", "studentId"],
    ["payments", "studentId"],
    ["application_requests", "studentId"],
    ["urgent_requests", "studentId"],
    ["reviews", "studentId"],
    ["user_notifications", "userId"],
    ["chats", "threadId"],
  ];
  let n = 0;
  for (const [col, field] of collections) {
    n += await deleteByQuery(
      db,
      db.collection(col).where(field, "==", uid),
      `${col}`,
      dryRun,
    );
  }
  const threadRef = db.collection("threads").doc(uid);
  const threadSnap = await threadRef.get();
  if (threadSnap.exists) {
    n += 1;
    if (!dryRun) await threadRef.delete();
    console.log("  threads: 1");
  }
  const userRef = db.collection("users").doc(uid);
  const userSnap = await userRef.get();
  if (userSnap.exists) {
    n += 1;
    if (!dryRun) await userRef.delete();
    console.log("  users: 1");
  }
  const phoneSnap = await db.collection("phone_registry").where("userId", "==", uid).get();
  if (!phoneSnap.empty) {
    if (!dryRun) {
      const batch = db.batch();
      phoneSnap.docs.forEach((d) => batch.delete(d.ref));
      await batch.commit();
    }
    console.log(`  phone_registry: ${phoneSnap.size}`);
    n += phoneSnap.size;
  }
  const emailSnap = await db.collection("email_registry").where("userId", "==", uid).get();
  if (!emailSnap.empty) {
    if (!dryRun) {
      const batch = db.batch();
      emailSnap.docs.forEach((d) => batch.delete(d.ref));
      await batch.commit();
    }
    console.log(`  email_registry: ${emailSnap.size}`);
    n += emailSnap.size;
  }
  const nidSnap = await db.collection("national_id_registry").where("userId", "==", uid).get();
  if (!nidSnap.empty) {
    if (!dryRun) {
      const batch = db.batch();
      nidSnap.docs.forEach((d) => batch.delete(d.ref));
      await batch.commit();
    }
    console.log(`  national_id_registry: ${nidSnap.size}`);
    n += nidSnap.size;
  }
  return n;
}

async function listAllAuthUsers(auth) {
  const users = [];
  let pageToken;
  do {
    const res = await auth.listUsers(1000, pageToken);
    users.push(...res.users);
    pageToken = res.pageToken;
  } while (pageToken);
  return users;
}

async function main() {
  const dryRun = process.argv.includes("--dry-run");
  const confirm = process.argv.includes("--confirm");
  const keepArg = process.argv.find((a) => a.startsWith("--keep="));
  const keepEmails = new Set(
    (keepArg ? keepArg.slice("--keep=".length) : "")
      .split(",")
      .map((e) => e.trim().toLowerCase())
      .filter(Boolean),
  );

  if (!dryRun && !confirm) {
    console.error("Use --dry-run to preview, or --confirm to delete.");
    process.exit(1);
  }

  init();
  const db = getFirestore();
  const auth = getAuth();

  const userDocs = await db.collection("users").get();
  const toDelete = [];
  const toKeep = [];

  for (const doc of userDocs.docs) {
    const data = doc.data();
    const email = (data.email || "").toLowerCase();
    const isAdmin = data.role === "admin";
    const keep = isAdmin || keepEmails.has(email);
    if (keep) toKeep.push({ uid: doc.id, email, role: data.role });
    else toDelete.push({ uid: doc.id, email, role: data.role || "student" });
  }

  const authUsers = await listAllAuthUsers(auth);
  const authOnlyDelete = [];
  for (const u of authUsers) {
    const email = (u.email || "").toLowerCase();
    const inFirestore = userDocs.docs.some((d) => d.id === u.uid);
    const firestoreRole = inFirestore ? userDocs.docs.find((d) => d.id === u.uid).data().role : null;
    const isAdmin = firestoreRole === "admin";
    const keep = isAdmin || keepEmails.has(email);
    if (!keep && !toDelete.some((x) => x.uid === u.uid)) {
      authOnlyDelete.push({ uid: u.uid, email });
    }
  }

  console.log(dryRun ? "\n=== DRY RUN (no changes) ===\n" : "\n=== DELETING ===\n");
  console.log("Keep:", toKeep.length ? toKeep.map((x) => `${x.email || x.uid} (${x.role})`).join(", ") : "(none)");
  console.log("Delete Firestore students:", toDelete.length);
  for (const s of toDelete) console.log(`  - ${s.email || s.uid}`);
  if (authOnlyDelete.length) {
    console.log("Delete Auth-only (no users doc):", authOnlyDelete.length);
    for (const s of authOnlyDelete) console.log(`  - ${s.email || s.uid}`);
  }

  if (dryRun) {
    console.log("\nRun with --confirm to apply.");
    return;
  }

  let deleted = 0;
  for (const s of toDelete) {
    console.log(`\nStudent ${s.email || s.uid}:`);
    await deleteStudentData(db, s.uid, false);
    try {
      await auth.deleteUser(s.uid);
      console.log("  auth: deleted");
      deleted += 1;
    } catch (e) {
      console.warn("  auth:", e.message);
    }
  }
  for (const s of authOnlyDelete) {
    try {
      await auth.deleteUser(s.uid);
      console.log(`Auth-only deleted: ${s.email || s.uid}`);
      deleted += 1;
    } catch (e) {
      console.warn(`Auth-only ${s.uid}:`, e.message);
    }
  }

  const otpSnap = await db.collection("email_otp_sessions").get();
  if (!otpSnap.empty) {
    const batch = db.batch();
    otpSnap.docs.forEach((d) => batch.delete(d.ref));
    await batch.commit();
    console.log(`\nCleared email_otp_sessions: ${otpSnap.size}`);
  }

  console.log(`\nDone. Removed ${deleted} Auth account(s). Kept ${toKeep.length} admin(s).`);
  console.log("Universities / news / FAQ were NOT touched.");
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
