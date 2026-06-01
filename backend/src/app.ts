import express from "express";
import cors from "cors";
import { createServer } from "http";
import { Server as SocketIOServer } from "socket.io";
import { env } from "./config/env";
import { applySecurityMiddlewares } from "./middleware/security";
import authRoutes from "./interfaces/http/routes/auth.routes";
import adminRoutes from "./interfaces/http/routes/admin.routes";
import healthRoutes from "./interfaces/http/routes/health.routes";

export function createApp() {
  const app = express();

  app.use(
    cors({
      origin: env.corsOrigins.length ? env.corsOrigins : "*",
      credentials: true,
    }),
  );

  app.use(express.json({ limit: "5mb" }));

  applySecurityMiddlewares(app);

  app.use("/api", healthRoutes);
  app.use("/api/auth", authRoutes);
  app.use("/api/admin", adminRoutes);

  const httpServer = createServer(app);
  const io = new SocketIOServer(httpServer, {
    cors: {
      origin: env.corsOrigins.length ? env.corsOrigins : "*",
    },
  });

  io.on("connection", (socket) => {
    // Placeholder: will extend with chat, presence, typing indicators in Phase 3
    console.log("Client connected", socket.id);
    socket.on("disconnect", () => {
      console.log("Client disconnected", socket.id);
    });
  });

  return { app, httpServer, io };
}

