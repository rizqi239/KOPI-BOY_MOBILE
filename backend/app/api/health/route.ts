import { getSql } from "../../../lib/db";
import { corsHeaders, json, optionsResponse } from "../../../lib/http";

export function OPTIONS() {
  return optionsResponse();
}

export async function GET() {
  try {
    const sql = getSql();
    await sql`SELECT 1`;
    return json({ ok: true }, 200);
  } catch (error) {
    return json({ ok: false, error: error instanceof Error ? error.message : "Database unavailable" }, 503);
  }
}
