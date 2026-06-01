const crypto = require("crypto");
const fs = require("fs");
const path = require("path");
const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { initializeApp, cert, getApps } = require("firebase-admin/app");
const { getFirestore, FieldValue, Timestamp } = require("firebase-admin/firestore");
const { getAuth } = require("firebase-admin/auth");
const nodemailer = require("nodemailer");
const { checkRateLimit, recordRequest } = require("./rateLimit");

// Performance monitoring
const FUNCTION_TIMEOUT_MS = 60000; // 60 seconds

// Initialize Firebase Admin
function initFirebaseAdmin() {
  if (getApps().length > 0) return;

  const keyPath =
    process.env.GOOGLE_APPLICATION_CREDENTIALS ||
    path.join(__dirname, "service-account.json");

  if (fs.existsSync(keyPath)) {
    const serviceAccount = JSON.parse(fs.readFileSync(keyPath, "utf8"));
    initializeApp({ credential: cert(serviceAccount) });
    return;
  }

  initializeApp();
}

initFirebaseAdmin();

// Constants
const OTP_TTL_MS = 10 * 60 * 1000;
const RESEND_COOLDOWN_MS = 60 * 1000;
const MAX_ATTEMPTS = 5;

function normalizeEmail(input) {
  return String(input || "").trim().toLowerCase();
}

function emailDocId(email) {
  return crypto.createHash("sha256").update(normalizeEmail(email)).digest("hex").slice(0, 40);
}

/** سجل إيميل واحد = حساب طالب واحد (لا تسجيل مرتين بنفس الإيميل). */
function emailRegistryDocId(email) {
  return normalizeEmail(email).replace(/[^a-z0-9]/g, "_");
}

// Helper function for performance monitoring
function withPerformanceLogging(functionName, fn) {
  return async (...args) => {
    const startTime = Date.now();
    console.log(`[${functionName}] Started`);
    
    try {
      const result = await fn(...args);
      const duration = Date.now() - startTime;
      console.log(`[${functionName}] Completed in ${duration}ms`);
      
      // Log performance metrics
      if (duration > 1000) {
        console.warn(`[${functionName}] Slow execution: ${duration}ms`);
      }
      
      return result;
    } catch (error) {
      const duration = Date.now() - startTime;
      console.error(`[${functionName}] Failed after ${duration}ms:`, error);
      throw error;
    }
  };
}

// Helper function for structured logging
function logEvent(event, data = {}) {
  console.log(JSON.stringify({
    timestamp: new Date().toISOString(),
    event,
    ...data
  }));
}

// Helper function for error logging
function logError(functionName, error, context = {}) {
  console.error(JSON.stringify({
    timestamp: new Date().toISOString(),
    level: 'error',
    function: functionName,
    error: error.message,
    stack: error.stack,
    context
  }));
}

// Helper function for input validation
function validateEmail(email) {
  if (!email || typeof email !== 'string') {
    throw new HttpsError('invalid-argument', 'البريد الإلكتروني مطلوب');
  }
  const normalized = email.trim().toLowerCase();
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(normalized)) {
    throw new HttpsError('invalid-argument', 'صيغة البريد الإلكتروني غير صحيحة');
  }
  return normalized;
}

// Helper function for input sanitization
function sanitizeInput(input) {
  if (typeof input !== 'string') return input;
  // Remove potentially dangerous characters
  return input.replace(/[<>]/g, '');
}

const callableOpts = { 
  region: "us-central1",
  maxInstances: 100,
  timeoutSeconds: 60
};

async function assertAdmin(request) {
  if (!request.auth?.uid) {
    throw new HttpsError("unauthenticated", "يجب تسجيل الدخول كأدمن");
  }
  const db = getFirestore();
  const adminDoc = await db.collection("users").doc(request.auth.uid).get();
  const data = adminDoc.data();
  if (!data || data.role !== "admin") {
    throw new HttpsError("permission-denied", "صلاحيات أدمن فقط");
  }
  return data;
}

/** أدمن: تحديث إيميل/كلمة مرور وبيانات Firestore للطالب */
exports.adminUpdateStudent = onCall(callableOpts, async (request) => {
  await assertAdmin(request);

  const studentId = String(request.data?.studentId || "").trim();
  const email = request.data?.email != null ? String(request.data.email).trim() : null;
  const password = request.data?.password != null ? String(request.data.password).trim() : null;
  const profile = request.data?.profile;

  if (!studentId) {
    throw new HttpsError("invalid-argument", "معرّف الطالب مطلوب");
  }
  if (email && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
    throw new HttpsError("invalid-argument", "إيميل غير صالح");
  }
  if (password && password.length < 6) {
    throw new HttpsError("invalid-argument", "كلمة المرور 6 أحرف على الأقل");
  }

  const auth = getAuth();
  const db = getFirestore();

  const authUpdates = {};
  if (email) authUpdates.email = email;
  if (password) authUpdates.password = password;
  if (Object.keys(authUpdates).length > 0) {
    await auth.updateUser(studentId, authUpdates);
  }

  if (profile && typeof profile === "object") {
    // Add updatedAt to profile
    const profileWithTimestamp = {
      ...profile,
      updatedAt: FieldValue.serverTimestamp()
    };
    await db.collection("users").doc(studentId).set(profileWithTimestamp, { merge: true });
  }

  return { ok: true };
});

function normalizeEmail(input) {
  return String(input || "").trim().toLowerCase();
}

function emailDocId(email) {
  return crypto.createHash("sha256").update(normalizeEmail(email)).digest("hex").slice(0, 40);
}

/** سجل إيميل واحد = حساب طالب واحد (لا تسجيل مرتين بنفس الإيميل). */
function emailRegistryDocId(email) {
  return normalizeEmail(email).replace(/[^a-z0-9]/g, "_");
}

function smtpConfig() {
  const host = process.env.SMTP_HOST;
  const user = process.env.SMTP_USER;
  const pass = process.env.SMTP_PASS;
  if (!host || !user || !pass) return null;
  return {
    host,
    port: Number(process.env.SMTP_PORT || 587),
    secure: process.env.SMTP_SECURE === "true",
    auth: { user, pass },
  };
}

async function sendOtpEmail(toEmail, code) {
  const cfg = smtpConfig();
  const isEmulator = process.env.FUNCTIONS_EMULATOR === "true";

  if (!cfg) {
    if (isEmulator) {
      console.log("");
      console.log("==================================================");
      console.log("  GOUNI EMAIL OTP (SMTP not set — dev code):");
      console.log("  Email:", toEmail);
      console.log("  Code:", code);
      console.log("==================================================");
      console.log("");
      return { channel: "dev-console" };
    }
    throw new HttpsError(
      "failed-precondition",
      "إرسال الإيميل غير مفعّل — اضبط SMTP_HOST و SMTP_USER و SMTP_PASS في functions",
    );
  }

  const transporter = nodemailer.createTransport(cfg);
  const from = process.env.SMTP_FROM || `GoUni <${cfg.auth.user}>`;
  await transporter.sendMail({
    from,
    to: toEmail,
    subject: "كود الدخول — GoUni",
    text: `كود الدخول: ${code}\nصالح لمدة 5 دقائق.\nلا تشارك الكود مع أحد.`,
    html: `<div dir="rtl" style="font-family:Arial,sans-serif"><h2>GoUni</h2><p>كود الدخول:</p><p style="font-size:28px;font-weight:bold;letter-spacing:4px">${code}</p><p style="color:#666">صالح 5 دقائق. لا تشارك الكود.</p></div>`,
  });
  return { channel: "email" };
}

/** إرسال OTP على إيميل الطالب (SMTP مجاني — Gmail / Brevo …) */
exports.sendEmailOtp = onCall(callableOpts, async (request) => {
  try {
    const email = normalizeEmail(request.data?.email);
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
      throw new HttpsError("invalid-argument", "البريد الإلكتروني غير صحيح");
    }

    const db = getFirestore();
    const ref = db.collection("email_otp_sessions").doc(emailDocId(email));
    const snap = await ref.get();
    const now = Date.now();

    if (snap.exists) {
      const lastSent = snap.data()?.sentAt?.toMillis?.() ?? 0;
      if (now - lastSent < RESEND_COOLDOWN_MS) {
        const waitSec = Math.ceil((RESEND_COOLDOWN_MS - (now - lastSent)) / 1000);
        throw new HttpsError("resource-exhausted", `انتظر ${waitSec} ثانية قبل إعادة الإرسال`);
      }
    }

    const code = randomOtp();
    const channel = await sendOtpEmail(email, code);

    await ref.set({
      email,
      codeHash: crypto.createHash("sha256").update(code).digest("hex"),
      attempts: 0,
      sentAt: FieldValue.serverTimestamp(),
      expiresAt: Timestamp.fromMillis(now + OTP_TTL_MS),
    });

    const response = { ok: true, channel };
    if (channel.channel === "dev-console") {
      response.devOtpLogged = true;
      response.hintAr = "وضع التطوير — الكود في سجل Functions";
    }
    return response;
  } catch (err) {
    if (err instanceof HttpsError) throw err;
    console.error("sendEmailOtp unhandled", err);
    throw new HttpsError(
      "internal",
      "فشل إرسال الإيميل — تحقق من إعدادات SMTP في functions/.env",
    );
  }
});

/** التحقق من OTP والدخول بحساب الإيميل (ينشئ حساباً جديداً إن لزم) */
exports.verifyEmailOtp = onCall(callableOpts, async (request) => {
  try {
    const email = normalizeEmail(request.data?.email);
    const code = String(request.data?.code || "").trim();

    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
      throw new HttpsError("invalid-argument", "البريد الإلكتروني غير صحيح");
    }
    if (!/^\d{6}$/.test(code)) {
      throw new HttpsError("invalid-argument", "الكود 6 أرقام");
    }

    const db = getFirestore();
    const ref = db.collection("email_otp_sessions").doc(emailDocId(email));
    const snap = await ref.get();

    if (!snap.exists) {
      throw new HttpsError("not-found", "اطلب كوداً جديداً أولاً");
    }

    const data = snap.data();
    const expiresAt = data.expiresAt?.toMillis?.() ?? 0;
    if (Date.now() > expiresAt) {
      await ref.delete();
      throw new HttpsError("deadline-exceeded", "انتهت صلاحية الكود — اطلب كوداً جديداً");
    }

    const attempts = (data.attempts || 0) + 1;
    if (attempts > MAX_ATTEMPTS) {
      await ref.delete();
      throw new HttpsError("resource-exhausted", "محاولات كثيرة — اطلب كوداً جديداً");
    }

    const codeHash = crypto.createHash("sha256").update(code).digest("hex");
    if (codeHash !== data.codeHash) {
      await ref.update({ attempts });
      throw new HttpsError("permission-denied", "الكود غير صحيح");
    }

    await ref.delete();

    const auth = getAuth();
    const regRef = db.collection("email_registry").doc(emailRegistryDocId(email));
    const regSnap = await regRef.get();
    let uid;

    if (regSnap.exists) {
      uid = regSnap.data().userId;
      try {
        await auth.getUser(uid);
      } catch (err) {
        if (err.code === "auth/user-not-found") {
          await regRef.delete();
          uid = null;
        } else {
          throw err;
        }
      }
    }

    if (!uid) {
      try {
        const existing = await auth.getUserByEmail(email);
        uid = existing.uid;
      } catch (err) {
        if (err.code !== "auth/user-not-found") {
          console.error("getUserByEmail", err);
          throw new HttpsError("internal", "فشل التحقق من الحساب");
        }
        uid = null;
      }
    }

    if (!uid) {
      const usersByEmail = await db
        .collection("users")
        .where("email", "==", email)
        .limit(1)
        .get();
      if (!usersByEmail.empty) {
        uid = usersByEmail.docs[0].id;
      }
    }

    if (!uid) {
      const created = await auth.createUser({ email, emailVerified: true });
      uid = created.uid;
    }

    const regOwner = regSnap.exists ? regSnap.data().userId : null;
    if (regOwner && regOwner !== uid) {
      throw new HttpsError(
        "already-exists",
        "هذا الإيميل مسجّل مسبقاً — سجّل دخول بنفس الإيميل",
      );
    }

    await regRef.set(
      {
        userId: uid,
        email,
        updatedAt: FieldValue.serverTimestamp(),
        ...(regSnap.exists ? {} : { createdAt: FieldValue.serverTimestamp() }),
      },
      { merge: true },
    );

    const userRef = db.collection("users").doc(uid);
    const userSnap = await userRef.get();
    const patch = {
      email,
      updatedAt: FieldValue.serverTimestamp(),
    };
    if (!userSnap.exists || !userSnap.data()?.role) {
      patch.role = "student";
    }
    if (!userSnap.exists || !userSnap.data()?.createdAt) {
      patch.createdAt = FieldValue.serverTimestamp();
    }
    patch.hasPassword = true;
    await userRef.set(patch, { merge: true });

    const profileDoc = await userRef.get();
    const p = profileDoc.data() || {};

    try {
      const customToken = await auth.createCustomToken(uid, { email });
      return {
        customToken,
        uid,
        profile: {
          email: p.email || email,
          role: p.role || "student",
          name: p.name || "",
          profileComplete: p.profileComplete === true,
          hasPassword: p.hasPassword === true,
          phoneE164: p.phone || "",
        },
      };
    } catch (err) {
      console.error("createCustomToken failed", err);
      throw new HttpsError("internal", "فشل تسجيل الدخول — حاول مرة أخرى");
    }
  } catch (err) {
    if (err instanceof HttpsError) throw err;
    console.error("verifyEmailOtp unhandled", err);
    throw new HttpsError(
      "internal",
      "خطأ مؤقت — حاول مرة أخرى أو تواصل مع الدعم",
    );
  }
});

/** أدمن: إضافة جامعة جديدة */
exports.addUniversity = onCall(callableOpts, async (request) => {
  try {
    await assertAdmin(request);
    
    const { name, nameEn, imageUrl, type, faculties } = request.data || {};
    
    // Validate inputs
    if (!name || !imageUrl) {
      throw new HttpsError("invalid-argument", "البيانات المطلوبة ناقصة");
    }
    
    if (!type || !faculties || !Array.isArray(faculties) || faculties.length === 0) {
      throw new HttpsError("invalid-argument", "يجب تحديد نوع الجامعة والكليات");
    }
    
    const db = getFirestore();
    const universityRef = db.collection("universities").doc();
    
    await universityRef.set({
      id: universityRef.id,
      name: sanitizeInput(name),
      nameEn: sanitizeInput(nameEn || name),
      imageUrl,
      type: sanitizeInput(type),
      majors: faculties,
      createdAt: FieldValue.serverTimestamp(),
      createdBy: request.auth.uid,
      active: true,
    });
    
    logEvent('university_added', {
      universityId: universityRef.id,
      adminId: request.auth.uid,
      name
    });
    
    return {
      success: true,
      id: universityRef.id,
      message: "تم إضافة الجامعة بنجاح"
    };
  } catch (err) {
    logError('addUniversity', err, { data: request.data });
    if (err instanceof HttpsError) throw err;
    throw new HttpsError(
      "internal",
      err.message || "خطأ في إضافة الجامعة"
    );
  }
});
