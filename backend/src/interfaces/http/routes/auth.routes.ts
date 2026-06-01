import { Router } from "express";
import jwt from "jsonwebtoken";
import { z } from "zod";
import { env } from "../../../config/env";
import { Role } from "../../../domain/roles";
import { db } from "../../../infrastructure/db/pool";
import { verifyFirebaseIdToken } from "../../../infrastructure/firebase/admin";

const router = Router();

const otpLoginSchema = z.object({
  phone: z.string().min(10).max(20),
  firebaseIdToken: z.string().min(10),
});

router.post("/otp-login", async (req, res) => {
  const parseResult = otpLoginSchema.safeParse(req.body);
  if (!parseResult.success) {
    return res.status(400).json({ errors: parseResult.error.flatten() });
  }

  const { phone, firebaseIdToken } = parseResult.data;

  try {
    const decoded = await verifyFirebaseIdToken(firebaseIdToken);
    const firebaseUid = decoded.uid;

    const existing = await db.query(
      `SELECT id, phone, role FROM users WHERE firebase_uid = $1 OR phone = $2 LIMIT 1`,
      [firebaseUid, phone],
    );

    let userId: string;
    let role: Role;

    if (existing.rowCount && existing.rows[0]) {
      userId = existing.rows[0].id;
      role = existing.rows[0].role as Role;
      await db.query(
        `UPDATE users SET firebase_uid = $1, phone = $2, updated_at = NOW() WHERE id = $3`,
        [firebaseUid, phone, userId],
      );
    } else {
      const inserted = await db.query(
        `INSERT INTO users (firebase_uid, phone, role) VALUES ($1, $2, 'STUDENT') RETURNING id, role`,
        [firebaseUid, phone],
      );
      userId = inserted.rows[0].id;
      role = inserted.rows[0].role as Role;
    }

    const accessToken = jwt.sign(
      { id: userId, phone, role, firebaseUid },
      env.jwtAccessSecret,
      { expiresIn: env.jwtAccessTtl },
    );

    const refreshToken = jwt.sign(
      { id: userId, phone, role, firebaseUid },
      env.jwtRefreshSecret,
      { expiresIn: env.jwtRefreshTtl },
    );

    return res.json({
      accessToken,
      refreshToken,
      user: { id: userId, phone, role },
    });
  } catch (err) {
    console.error("otp-login failed", err);
    return res.status(401).json({ message: "Invalid Firebase token" });
  }
});

const refreshSchema = z.object({
  refreshToken: z.string(),
});

router.post("/refresh", (req, res) => {
  const parsed = refreshSchema.safeParse(req.body);
  if (!parsed.success) {
    return res.status(400).json({ errors: parsed.error.flatten() });
  }

  try {
    const payload = jwt.verify(
      parsed.data.refreshToken,
      env.jwtRefreshSecret,
    ) as {
      id: string;
      phone: string;
      role: Role;
      firebaseUid?: string;
    };

    const accessToken = jwt.sign(
      {
        id: payload.id,
        phone: payload.phone,
        role: payload.role,
        firebaseUid: payload.firebaseUid,
      },
      env.jwtAccessSecret,
      { expiresIn: env.jwtAccessTtl },
    );

    return res.json({ accessToken });
  } catch {
    return res.status(401).json({ message: "Invalid refresh token" });
  }
});

export default router;
