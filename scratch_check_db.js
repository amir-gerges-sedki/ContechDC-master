import { db } from "../ContechDC-master/backend/db.js";

console.log("=== TABLES ===");
const tables = db.prepare("SELECT name FROM sqlite_master WHERE type='table'").all();
console.log(tables);

console.log("\n=== USERS ===");
console.log(db.prepare("SELECT username, role, department, phone, allowed_request_types FROM users").all());

console.log("\n=== PROJECTS ===");
console.log(db.prepare("SELECT * FROM projects").all());

console.log("\n=== SETTINGS KEYS ===");
console.log(db.prepare("SELECT key FROM settings").all());

for (const t of ["irs", "revs", "shopdrawings"]) {
  const count = db.prepare(`SELECT count(*) as c FROM ${t}`).get().c;
  console.log(`\n=== ${t} (${count} rows) ===`);
  if (count > 0) {
    console.log(db.prepare(`SELECT * FROM ${t} LIMIT 3`).all());
  }
}
