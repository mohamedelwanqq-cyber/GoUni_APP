import { Pool } from "pg";
import { env } from "../../config/env";

export const db = new Pool({
  connectionString: env.pgUrl,
  max: 10,
  idleTimeoutMillis: 30000,
});

db.on("error", (err) => {
  // In production you would log this to an observability platform
  console.error("Unexpected PG pool error", err);
});

