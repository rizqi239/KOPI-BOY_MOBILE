import { getSql } from "../../../../lib/db";
import { errorMessage, json, optionsResponse } from "../../../../lib/http";

export function OPTIONS() {
  return optionsResponse();
}

export async function DELETE(_request: Request, context: { params: Promise<{ id: string }> }) {
  try {
    const { id } = await context.params;
    const sql = getSql();
    const rows = await sql`DELETE FROM sales_orders WHERE id = ${id} RETURNING id`;
    const affected = Array.isArray(rows) ? rows : [];
    if (affected.length === 0) return json({ error: "Order not found" }, 404);
    return json({ ok: true });
  } catch (error) {
    return json({ error: errorMessage(error) }, 500);
  }
}
