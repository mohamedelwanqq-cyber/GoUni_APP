import admin from "firebase-admin";
import { env } from "../../config/env";

let initialized = false;

export function getFirebaseAdmin() {
  if (!initialized) {
    if (env.firebaseProjectId && env.firebaseClientEmail && env.firebasePrivateKey) {
      admin.initializeApp({
        credential: admin.credential.cert({
          projectId: env.firebaseProjectId,
          clientEmail: env.firebaseClientEmail,
          privateKey: env.firebasePrivateKey.replace(/\\n/g, "\n"),
        }),
      });
    } else {
      admin.initializeApp();
    }
    initialized = true;
  }
  return admin;
}

export async function verifyFirebaseIdToken(idToken: string) {
  const firebase = getFirebaseAdmin();
  return firebase.auth().verifyIdToken(idToken);
}
