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
      SELECT id, created_at AS "createdAt", payment_method AS "paymentMethod",
             total, items
      FROM sales_orders
      ORDER BY created_at DESC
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
    const createdAt = typeof body.createdAt === "string" ? body.createdAt : "";
    const paymentMethod = typeof body.paymentMethod === "string" ? body.paymentMethod : "Tunai";
    const items = Array.isArray(body.items) ? body.items : [];
    const total = items.reduce((sum: number, item: { price?: number; quantity?: number }) =>
      sum + (Number(item.price) || 0) * (Number(item.quantity) || 0), 0);

    if (!id || !createdAt || items.length === 0) {
      return json({ error: "id, createdAt, and at least one item are required" }, 400);
    }

    const sql = getSql();
    const rows = await sql`
      INSERT INTO sales_orders (id, created_at, payment_method, total, items)
      VALUES (${id}, ${createdAt}::timestamptz, ${paymentMethod}, ${total}, ${JSON.stringify(items)}::jsonb)
      ON CONFLICT (id) DO UPDATE SET
        created_at = EXCLUDED.created_at,
        payment_method = EXCLUDED.payment_method,
        total = EXCLUDED.total,
        items = EXCLUDED.items
      RETURNING id, created_at AS "createdAt", payment_method AS "paymentMethod", total, items
    `;
    return json(rows[0], 201);
  } catch (error) {
    return json({ error: errorMessage(error) }, 500);
  }
}
