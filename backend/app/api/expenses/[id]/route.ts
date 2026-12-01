import { getSql } from "../../../../lib/db";
import { errorMessage, json, optionsResponse } from "../../../../lib/http";

export function OPTIONS() {
  return optionsResponse();
}

export async function PUT(request: Request, context: { params: Promise<{ id: string }> }) {
  try {
    const { id } = await context.params;
    const body = await request.json();
    const description = typeof body.description === "string" ? body.description.trim() : "";
    const category = typeof body.category === "string" ? body.category.trim() : "";
    const amount = Number(body.amount);
    const spentAt = typeof body.spentAt === "string" ? body.spentAt : "";

    if (!description || !category || !spentAt || !Number.isInteger(amount) || amount <= 0) {
      return json({ error: "Invalid expense data" }, 400);
    }

    const sql = getSql();
    const rows = await sql`
      UPDATE expenses
      SET description = ${description}, category = ${category},
          amount = ${amount}, spent_at = ${spentAt}::timestamptz
      WHERE id = ${id}
      RETURNING id, description, category, amount, spent_at AS "spentAt"
    `;
    const affected = Array.isArray(rows) ? rows : [];
    if (affected.length === 0) return json({ error: "Expense not found" }, 404);
    return json(rows[0]);
  } catch (error) {
    return json({ error: errorMessage(error) }, 500);
  }
}

export async function DELETE(_request: Request, context: { params: Promise<{ id: string }> }) {
  try {
    const { id } = await context.params;
    const sql = getSql();
    const rows = await sql`DELETE FROM expenses WHERE id = ${id} RETURNING id`;
    const affected = Array.isArray(rows) ? rows : [];
    if (affected.length === 0) return json({ error: "Expense not found" }, 404);
    return json({ ok: true });
  } catch (error) {
    return json({ error: errorMessage(error) }, 500);
  }
}
