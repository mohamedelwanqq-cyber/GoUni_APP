/**
 * One-time: grant super admin in Firestore for an existing Auth user.
 * Usage (from functions/ folder):
 *   node scripts/set_super_admin.js admin@gouni.com
 *
 * Optional create if missing (set password via env, do not commit):
 *   set ADMIN_PASSWORD=YourPassword
 *   node scripts/set_super_admin.js admin@gouni.com --create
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

async function main() {
  const email = process.argv[2];
  const create = process.argv.includes("--create");
  if (!email) {
    console.error("Usage: node scripts/set_super_admin.js <email> [--create]");
    process.exit(1);
  }

  init();
  const auth = getAuth();
  const db = getFirestore();

  let user;
  try {
    user = await auth.getUserByEmail(email);
  } catch (e) {
    if (e.code === "auth/user-not-found" && create) {
      const password = process.env.ADMIN_PASSWORD;
      if (!password) {
        console.error("Set ADMIN_PASSWORD env var to create user.");
        process.exit(1);
      }
      user = await auth.createUser({ email, password, emailVerified: true });
      console.log("Created Auth user:", user.uid);
    } else {
      throw e;
    }
  }

  await db.collection("users").doc(user.uid).set(
    {
      email,
      name: email.split("@")[0],
      role: "admin",
      adminRole: "super",
      updatedAt: FieldValue.serverTimestamp(),
    },
    { merge: true },
  );

  console.log("OK — super admin:", email, "uid:", user.uid);
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
