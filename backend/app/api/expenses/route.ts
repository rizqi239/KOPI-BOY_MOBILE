import { getSql, initializeDatabase } from "../../../lib/db";
import { errorMessage, json, optionsResponse } from "../../../lib/http";

export function OPTIONS() {
  return optionsResponse();
}

export async function GET() {
  try {
    await initializeDatabase();
    const sql = getSql();
    const rows = await sql`
      SELECT id, description, category, amount, spent_at AS "spentAt"
      FROM expenses
      ORDER BY spent_at DESC
    `;
    return json(rows);
  } catch (error) {
    return json({ error: errorMessage(error) }, 500);
  }
}

export async function POST(request: Request) {
  try {
    await initializeDatabase();
    const body = await request.json();
    const id = typeof body.id === "string" ? body.id : "";
    const description = typeof body.description === "string" ? body.description.trim() : "";
    const category = typeof body.category === "string" ? body.category.trim() : "";
    const amount = Number(body.amount);
    const spentAt = typeof body.spentAt === "string" ? body.spentAt : "";

    if (!id || !description || !category || !spentAt || !Number.isInteger(amount) || amount <= 0) {
      return json({ error: "Invalid expense data" }, 400);
    }

    const sql = getSql();
    const rows = await sql`
      INSERT INTO expenses (id, description, category, amount, spent_at)
      VALUES (${id}, ${description}, ${category}, ${amount}, ${spentAt}::timestamptz)
      ON CONFLICT (id) DO UPDATE SET
        description = EXCLUDED.description,
        category = EXCLUDED.category,
        amount = EXCLUDED.amount,
        spent_at = EXCLUDED.spent_at
      RETURNING id, description, category, amount, spent_at AS "spentAt"
    `;
    return json(rows[0], 201);
  } catch (error) {
    return json({ error: errorMessage(error) }, 500);
  }
}
