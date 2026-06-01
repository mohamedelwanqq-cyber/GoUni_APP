import { Router } from "express";
import { getFirebaseAdmin } from "../../../infrastructure/firebase/admin";
import { authenticateJwt, authorizeRoles } from "../../../middleware/auth";

const router = Router();

router.use(authenticateJwt, authorizeRoles(["OWNER", "ADMIN", "STAFF"]));

router.get("/stats", async (_req, res) => {
  try {
    const db = getFirebaseAdmin().firestore();
    const [apps, users, payments] = await Promise.all([
      db.collection("applications").get(),
      db.collection("users").where("role", "==", "student").get(),
      db.collection("payments").get(),
    ]);

    let revenue = 0;
    let pendingReceipts = 0;
    payments.forEach((doc) => {
      const p = doc.data();
      if (p.status === "paid") revenue += Number(p.amount || 0);
      if (p.status === "pending_verification") pendingReceipts += 1;
    });

    let missingDocs = 0;
    apps.forEach((doc) => {
      const c = doc.data().completion as number | undefined;
      if ((c ?? 100) < 100) missingDocs += 1;
    });

    return res.json({
      totalStudents: users.size,
      totalApplications: apps.size,
      pendingReceipts,
      revenue,
      missingDocuments: missingDocs,
    });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ message: "Failed to load stats" });
  }
});

router.get("/applications", async (_req, res) => {
  try {
    const snap = await getFirebaseAdmin()
      .firestore()
      .collection("applications")
      .orderBy("createdAt", "desc")
      .limit(100)
      .get();
    const items = snap.docs.map((d) => ({ id: d.id, ...d.data() }));
    return res.json({ items });
  } catch (err) {
    return res.status(500).json({ message: "Failed to load applications" });
  }
});

router.get("/payments", async (_req, res) => {
  try {
    const snap = await getFirebaseAdmin()
      .firestore()
      .collection("payments")
      .limit(200)
      .get();
    const items = snap.docs.map((d) => ({ id: d.id, ...d.data() }));
    return res.json({ items });
  } catch (err) {
    return res.status(500).json({ message: "Failed to load payments" });
  }
});

router.patch("/payments/:id/verify", async (req, res) => {
  const approved = req.body.approved === true;
  try {
    await getFirebaseAdmin()
      .firestore()
      .collection("payments")
      .doc(req.params.id)
      .update({
        status: approved ? "paid" : "rejected",
        verifiedAt: new Date(),
      });
    return res.json({ ok: true });
  } catch (err) {
    return res.status(500).json({ message: "Verification failed" });
  }
});

export default router;
