import { getSql } from "../../../../lib/db";
import { errorMessage, json, optionsResponse } from "../../../../lib/http";

export function OPTIONS() {
  return optionsResponse();
}

export async function PUT(request: Request, context: { params: Promise<{ id: string }> }) {
  try {
    const { id } = await context.params;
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
      UPDATE menu_items
      SET name = ${name}, price = ${price}, category = ${category},
          image_url = ${imageUrl}, updated_at = NOW()
      WHERE id = ${id}::uuid
      RETURNING id::text, name, price, category, image_url AS "imageUrl"
    `;
    const affected = Array.isArray(rows) ? rows : [];
    if (affected.length === 0) return json({ error: "Menu item not found" }, 404);
    return json(rows[0]);
  } catch (error) {
    return json({ error: errorMessage(error) }, 500);
  }
}

export async function DELETE(_request: Request, context: { params: Promise<{ id: string }> }) {
  try {
    const { id } = await context.params;
    const sql = getSql();
    const rows = await sql`DELETE FROM menu_items WHERE id = ${id}::uuid RETURNING id::text`;
    const affected = Array.isArray(rows) ? rows : [];
    if (affected.length === 0) return json({ error: "Menu item not found" }, 404);
    return json({ ok: true });
  } catch (error) {
    return json({ error: errorMessage(error) }, 500);
  }
}
