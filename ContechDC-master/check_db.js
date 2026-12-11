import { db, listItems, listProjects } from "./backend/db.js";

console.log("=== USERS ===");
console.log(db.prepare("SELECT username, role, department FROM users").all());

console.log("\n=== PROJECTS ===");
console.log(listProjects());

console.log("\n=== ITEMS COUNTS ===");
console.log("items total:", db.prepare("SELECT count(*) as c FROM items").get().c);
console.log("irs:", listItems("irs").length);
console.log("revs:", listItems("revs").length);
console.log("shopdrawings:", listItems("shopdrawings").length);
