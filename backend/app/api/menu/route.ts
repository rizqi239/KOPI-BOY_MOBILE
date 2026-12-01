import { getSql, initializeDatabase } from "../../../lib/db";
import { errorMessage, json, optionsResponse } from "../../../lib/http";

export function OPTIONS() {
  return optionsResponse();
}

export async function GET() {
  try {
    await initializeDatabase();
    const sql = getSql();
    const items = await sql`
      SELECT id::text, name, price, category, image_url AS "imageUrl",
             created_at AS "createdAt", updated_at AS "updatedAt"
      FROM menu_items
      ORDER BY created_at ASC
    `;
    return json(items);
  } catch (error) {
    return json({ error: errorMessage(error) }, 500);
  }
}

export async function POST(request: Request) {
  try {
    await initializeDatabase();
    const body = await request.json();
    const name = typeof body.name === "string" ? body.name.trim() : "";
    const price = Number(body.price);
    const category = typeof body.category === "string" ? body.category.trim() : "";
    const imageUrl = typeof body.imageUrl === "string" ? body.imageUrl.trim() : null;

    if (!name || !category || !Number.isInteger(price) || price <= 0) {
      return json({ error: "Name, category, and a valid positive price are required" }, 400);
    }

    const sql = getSql();
    const rows = await sql`
      INSERT INTO menu_items (name, price, category, image_url)
      VALUES (${name}, ${price}, ${category}, ${imageUrl})
      RETURNING id::text, name, price, category, image_url AS "imageUrl"
    `;
    return json(rows[0], 201);
  } catch (error) {
    return json({ error: errorMessage(error) }, 500);
  }
}
