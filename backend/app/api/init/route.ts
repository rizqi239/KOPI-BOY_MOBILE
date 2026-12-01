import { initializeDatabase } from "../../../lib/db";
import { json, optionsResponse } from "../../../lib/http";

export function OPTIONS() {
  return optionsResponse();
}

export async function POST() {
  try {
    await initializeDatabase();
    return json({ ok: true, message: "Database initialized" });
  } catch (error) {
    return json({ ok: false, error: error instanceof Error ? error.message : "Initialization failed" }, 500);
  }
}
