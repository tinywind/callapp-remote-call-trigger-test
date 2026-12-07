import os from "node:os";
import {defineConfig} from "vitest/config";

const defaultMaxWorkers = Math.max(1, Math.floor(os.availableParallelism() / 2));
const configuredWorkers = Number.parseInt(process.env.VERIFY_WORKERS ?? "", 10);
const maxWorkers = Number.isInteger(configuredWorkers) && configuredWorkers > 0
  ? configuredWorkers
  : defaultMaxWorkers;

export default defineConfig({
  test: {
    environment: "jsdom",
    include: ["test/**/*.test.js"],
    maxWorkers
  }
});
