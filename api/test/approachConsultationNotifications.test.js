import test from "node:test";
import assert from "node:assert/strict";
import { loadController, response } from "./helpers.js";

async function fixture(paymentStatus = "paid") {
  const state = { clientSent: false, adminSent: false, clientClaim: false, adminClaim: false, failAdmin: false };
  const mails = [];
  const database = { query: async (sql) => {
    const admin = sql.includes("admin_notification");
    const sent = admin ? "adminSent" : "clientSent";
    const claim = admin ? "adminClaim" : "clientClaim";
    if (sql.startsWith("SELECT id, confirmation_token")) return [{ id: "booking", confirmation_token: "a".repeat(64), sent_at: state[sent], payment_status: paymentStatus }];
    if (sql.startsWith("UPDATE appointments")) {
      if (sql.includes("= NOW()") && sql.includes("INTERVAL 10 MINUTE")) {
        if (state[sent] || state[claim]) return { affectedRows: 0 };
        state[claim] = true;
      } else {
        if (sql.includes("= NOW()")) state[sent] = true;
        state[claim] = false;
      }
      return { affectedRows: 1 };
    }
    if (sql.includes("FROM appointments a JOIN")) return [{ appointment_number: "RDV-TEST", first_name: "Camille", last_name: "Test", email: "client@example.com", payment_status: paymentStatus, amount_cents: paymentStatus === "free" ? 0 : 5500, service_name: "Consultation", meeting_type: "online", available_date: "2027-01-15", start_time: "09:00:00", end_time: "10:00:00", duration_minutes: 60, platform_preference: "zoom", meeting_url: "https://meet.google.com/test" }];
    if (sql.includes("FROM parameters")) return [{ name: "H&H", email: "contact@example.com" }];
    throw new Error(sql);
  } };
  const service = await loadController("../services/appointmentConfirmation", database, { "mailer.js": { mailer: { sendMail: async mail => {
    if (state.failAdmin && mail.to === "manager@example.com") throw new Error("SMTP unavailable");
    mails.push(mail);
  } } } }, { SMTP_USER: "manager@example.com", MAIL_FROM_EMAIL: "sender@example.com", PUBLIC_SITE_URL: "https://hharmonie.com" });
  return { service, state, mails };
}

for (const status of ["paid", "free"]) test(`consultation ${status}: client and SMTP manager notified once`, async () => {
  const { service, mails } = await fixture(status);
  await Promise.all([service.sendAppointmentConfirmation("RDV-TEST"), service.sendAppointmentConfirmation("RDV-TEST")]);
  await service.sendAppointmentConfirmation("RDV-TEST");
  assert.equal(mails.length, 2);
  const admin = mails.find(mail => mail.to === "manager@example.com");
  assert.match(admin.subject, /Nouvelle consultation confirmée/);
  assert.match(admin.text, /Camille Test/);
  assert.match(admin.text, /Zoom/);
  assert.match(admin.text, /09:00/);
  assert.match(admin.text, /https:\/\/hharmonie.com\/admin\/appointments/);
  assert.ok(mails.some(mail => mail.to === "client@example.com"));
});
test("pending consultation sends neither email", async () => {
  const { service, mails } = await fixture("pending");
  await service.sendAppointmentConfirmation("RDV-TEST");
  assert.equal(mails.length, 0);
});
test("retrying manager failure does not resend client confirmation", async () => {
  const { service, mails, state } = await fixture();
  state.failAdmin = true;
  await assert.rejects(service.sendAppointmentConfirmation("RDV-TEST"), /SMTP unavailable/);
  assert.equal(mails.length, 1);
  state.failAdmin = false;
  await service.sendAppointmentConfirmation("RDV-TEST");
  assert.equal(mails.length, 2);
  assert.equal(state.adminSent, true);
});
test("approach settings are parameterized, validated and preserved when omitted", async () => {
  const calls = [];
  const database = { query: async (sql, params) => { calls.push({ sql, params }); return sql.startsWith("SELECT") ? [{ id: "settings" }] : { affectedRows: 1 }; } };
  const api = await loadController("parametersController", database);
  const saved = response();
  await api.upsertParameters({ body: { approach_title: "Notre approche", approach_phyto_text: "Texte personnalisé" } }, saved);
  assert.equal(saved.statusCode, 200);
  const update = calls.find(call => call.sql.startsWith("UPDATE"));
  assert.match(update.sql, /approach_title = \?/);
  assert.ok(update.params.includes("Texte personnalisé"));
  assert.equal(update.sql.includes("approach_gemmo_text"), false);
  calls.length = 0;
  const invalid = response();
  await api.upsertParameters({ body: { approach_title: { invalid: true } } }, invalid);
  assert.equal(invalid.statusCode, 400);
  assert.equal(calls.some(call => call.sql.startsWith("UPDATE")), false);
});
