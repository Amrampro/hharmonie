import { URL } from "node:url";
import { sendApiError } from "../utils/apiError.js";
// api/src/controllers/parametersController.js
import { query } from "../config/database.js";

export const getParameters = async (req, res) => {
  try {
    const rows = await query(
      "SELECT * FROM parameters ORDER BY created_at ASC LIMIT 1"
    );
    res.json({ parameters: rows[0] || null });
  } catch (e) {
    console.error("Get parameters error:", e);
    sendApiError(res, e);
  }
};

export const upsertParameters = async (req, res) => {
  try {
    const afterPurchaseLink = req.body?.whatsapp_after_purchase_link;
    if (afterPurchaseLink != null && afterPurchaseLink !== "") {
      try {
        const url = new URL(afterPurchaseLink);
        if (typeof afterPurchaseLink !== "string" || afterPurchaseLink.length > 1000 || url.protocol !== "https:" || url.username || url.password) throw new Error();
      } catch { return res.status(400).json({ error: "Le lien WhatsApp après achat doit être une adresse HTTPS valide." }); }
    }
    const rows = await query(
      "SELECT id FROM parameters ORDER BY created_at ASC LIMIT 1"
    );

    const payload = {
      promotional_text: req.body?.promotional_text ?? null,
      home_text: req.body?.home_text ?? null,
      story: req.body?.story ?? null,
      mission: req.body?.mission ?? null,
      vision: req.body?.vision ?? null,
      expertise: req.body?.expertise ?? null,
      name: req.body?.name ?? null,
      email: req.body?.email ?? null,
      address: req.body?.address ?? null,
      phone: req.body?.phone ?? null,
      enterprise_number: req.body?.enterprise_number ?? null,
      facebook_link: req.body?.facebook_link ?? null,
      instagram_link: req.body?.instagram_link ?? null,
      tiktok_link: req.body?.tiktok_link ?? null,
      twitter_link: req.body?.twitter_link ?? null,
      whatsapp_link: req.body?.whatsapp_link ?? null,
      whatsapp_after_purchase_link: afterPurchaseLink?.trim() || null,

      // ✅ new
      logo_navbar: req.body?.logo_navbar ?? null,
      logo_footer: req.body?.logo_footer ?? null,
    };

    // Only these explicit content fields may become SQL column names.
    for (const key of ["approach_title", "approach_intro", "approach_description", "approach_phyto_title", "approach_phyto_text", "approach_gemmo_title", "approach_gemmo_text", "approach_nutri_title", "approach_nutri_text", "approach_note"]) {
      if (!Object.hasOwn(req.body || {}, key)) continue;
      const value = req.body[key];
      if (value !== null && (typeof value !== "string" || value.length > 10000)) {
        return res.status(400).json({ error: "Les textes de Notre approche doivent contenir au maximum 10 000 caractères." });
      }
      payload[key] = value === null ? null : value.trim();
    }
    const columns = Object.keys(payload);

    if (rows[0]) {
      const id = rows[0].id;

      await query(`UPDATE parameters SET ${columns.map(key => `${key} = ?`).join(", ")} WHERE id = ?`, [...Object.values(payload), id]);

      const [updated] = await query("SELECT * FROM parameters WHERE id = ?", [
        id,
      ]);
      return res.json({ parameters: updated });
    }

    // create first row
    const idRows = await query("SELECT UUID() AS id");
    const id = idRows[0].id;

    await query(`INSERT INTO parameters (id, ${columns.join(", ")}) VALUES (?, ${columns.map(() => "?").join(", ")})`, [id, ...Object.values(payload)]);

    const [created] = await query("SELECT * FROM parameters WHERE id = ?", [
      id,
    ]);
    return res.status(201).json({ parameters: created });
  } catch (e) {
    console.error("Upsert parameters error:", e);
    sendApiError(res, e);
  }
};

// A dedicated update avoids overwriting contact details or other site settings.
export async function updateAllProductsImage(req, res) {
  try {
    const image = req.body?.image_url;
    if (image !== null && (typeof image !== "string" || image.length > 1000 || !/^(https?:\/\/|\/uploads\/)/i.test(image))) {
      return res.status(400).json({ error: "Image invalide." });
    }
    const [existing] = await query("SELECT id FROM parameters ORDER BY created_at ASC LIMIT 1");
    if (existing) await query("UPDATE parameters SET all_products_image = ? WHERE id = ?", [image, existing.id]);
    else await query("INSERT INTO parameters (id, all_products_image) VALUES (UUID(), ?)", [image]);
    return res.json({ success: true });
  } catch (error) { sendApiError(res, error); }
}
