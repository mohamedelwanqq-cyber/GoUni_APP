import { createApp } from "./app";
import { env } from "./config/env";

const { httpServer } = createApp();

httpServer.listen(env.port, () => {
  console.log(`GoUni backend listening on port ${env.port}`);
});

