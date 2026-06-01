import rateLimit from "express-rate-limit";
import helmet from "helmet";
import { Express } from "express";

export function applySecurityMiddlewares(app: Express) {
  app.use(
    helmet({
      crossOriginResourcePolicy: { policy: "cross-origin" },
    }),
  );

  const apiLimiter = rateLimit({
    windowMs: 15 * 60 * 1000,
    max: 300,
    standardHeaders: true,
    legacyHeaders: false,
  });

  app.use("/api/", apiLimiter);
}

