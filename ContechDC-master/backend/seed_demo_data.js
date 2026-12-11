import crypto from "node:crypto";
import { db, hashPassword, listProjects, saveItem, saveProject, setSetting } from "./db.js";

const now = new Date().toISOString();
const today = now.slice(0, 10);

console.log("Seeding Contech DC demo data...");

// 1. Seed Projects
const projects = [
  {
    name: "BADYA-OCTOBER",
    description: "Badya Palm Hills Master Community - Phase 1 Residential Complex",
    counters: { ARCH: 4, Civil: 8, ELECT: 3, MECH: 3, SURV: 2, CPR: 3, SD_Civil: 5, SD_ARCH: 3 },
  },
  {
    name: "NEW-CAPITAL-TOWER",
    description: "Iconic Commercial High-Rise Tower - Central Business District",
    counters: { ARCH: 2, Civil: 6, ELECT: 4, MECH: 4, SURV: 1, CPR: 2, SD_Civil: 3, SD_ARCH: 2 },
  },
  {
    name: "ZAYED-RESIDENCE",
    description: "Luxury Residential Compound - 6th of October / Sheikh Zayed",
    counters: { ARCH: 2, Civil: 3, ELECT: 1, MECH: 1, SURV: 1, CPR: 1, SD_Civil: 2, SD_ARCH: 1 },
  },
];

for (const p of projects) {
  saveProject(p);
  console.log(`- Project created: ${p.name}`);
}

// 2. Seed Location Rules for BADYA-OCTOBER
const locationRules = {
  "BADYA-OCTOBER": {
    rules: [
      { pattern: "Building A", type: "Residential", floors: ["Ground Floor", "1st Floor", "2nd Floor", "Roof"] },
      { pattern: "Building B", type: "Residential", floors: ["Ground Floor", "1st Floor", "2nd Floor", "Roof"] },
      { pattern: "Clubhouse", type: "Amenity", floors: ["Ground Floor", "Roof"] },
      { pattern: "Zone 1 Infrastructure", type: "External", floors: ["Roads & Utilities"] },
    ],
  },
  "NEW-CAPITAL-TOWER": {
    rules: [
      { pattern: "Podium", type: "Commercial", floors: ["Basement 1", "Ground Floor", "Level 1", "Level 2"] },
      { pattern: "Tower Core", type: "Office", floors: ["Typical Floor 1-10", "Typical Floor 11-20"] },
    ],
  },
};
setSetting("location_rules", locationRules);
console.log("- Location rules configured.");

// 3. Seed Users
const users = [
  {
    username: "civil_eng",
    password: "User@12345",
    fullname: "Ahmed Hassan",
    phone: "+20 100 111 2233",
    department: "Civil",
    role: "engineer",
    allowedRequestTypes: ["ir", "cpr", "sd"],
  },
  {
    username: "arch_eng",
    password: "User@12345",
    fullname: "Sarah Mahmoud",
    phone: "+20 101 222 3344",
    department: "ARCH",
    role: "engineer",
    allowedRequestTypes: ["ir", "sd"],
  },
  {
    username: "elect_eng",
    password: "User@12345",
    fullname: "Mohamed Ali",
    phone: "+20 102 333 4455",
    department: "ELECT",
    role: "engineer",
    allowedRequestTypes: ["ir", "sd"],
  },
  {
    username: "dc_controller",
    password: "User@12345",
    fullname: "Tarek Mostafa (DC Lead)",
    phone: "+20 103 444 5566",
    department: "N/A",
    role: "dc",
    allowedRequestTypes: ["ir", "cpr", "sd"],
  },
  {
    username: "head_civil",
    password: "User@12345",
    fullname: "Eng. Khaled Omar",
    phone: "+20 104 555 6677",
    department: "Civil",
    role: "head",
    allowedRequestTypes: ["ir", "cpr", "sd"],
  },
];

for (const u of users) {
  const existing = db.prepare("SELECT 1 FROM users WHERE username = ?").get(u.username);
  if (!existing) {
    db.prepare(`
      INSERT INTO users (username, password_hash, fullname, phone, department, role, allowed_request_types, created_at, updated_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    `).run(
      u.username,
      hashPassword(u.password),
      u.fullname,
      u.phone,
      u.department,
      u.role,
      JSON.stringify(u.allowedRequestTypes),
      now,
      now,
    );
    console.log(`- User created: ${u.username} (${u.role})`);
  }
}

// 4. Seed Documents (IR, CPR, TR, SD, REVISION)
const sampleDocs = [
  // IR Civil
  {
    collection: "irs",
    item: {
      id: crypto.randomUUID(),
      uniqueId: crypto.randomUUID(),
      irNo: "BADYA-CON-BADYA-OCTOBER-IR-ST-001",
      serialNumber: 1,
      requestType: "IR",
      project: "BADYA-OCTOBER",
      department: "Civil",
      location: "Building A - Ground Floor",
      locationType: "Residential",
      desc: "Inspection of steel reinforcement and formwork for Ground Floor columns C1 to C12.",
      user: "civil_eng",
      refDrawings: ["BADYA-OCTOBER-SD-ST-001"],
      refMethod: "MS-CIVIL-COLUMNS-01",
      isDone: true,
      isArchived: false,
      action: "A",
      actionUpdatedBy: "dc_controller",
      actionUpdatedAt: now,
      sentAt: today,
      receivedDate: today,
      createdAt: now,
    },
  },
  {
    collection: "irs",
    item: {
      id: crypto.randomUUID(),
      uniqueId: crypto.randomUUID(),
      irNo: "BADYA-CON-BADYA-OCTOBER-IR-ST-002",
      serialNumber: 2,
      requestType: "IR",
      project: "BADYA-OCTOBER",
      department: "Civil",
      location: "Building B - 1st Floor",
      locationType: "Residential",
      desc: "Inspection of slab shuttering, levels check, and rebar placement for zone 1.",
      user: "civil_eng",
      refDrawings: ["BADYA-OCTOBER-SD-ST-002"],
      isDone: true,
      isArchived: false,
      action: "B",
      actionUpdatedBy: "dc_controller",
      actionUpdatedAt: now,
      sentAt: today,
      receivedDate: today,
      createdAt: now,
    },
  },
  // IR Architectural
  {
    collection: "irs",
    item: {
      id: crypto.randomUUID(),
      uniqueId: crypto.randomUUID(),
      irNo: "BADYA-CON-BADYA-OCTOBER-IR-ARCH-001",
      serialNumber: 1,
      requestType: "IR",
      project: "BADYA-OCTOBER",
      department: "ARCH",
      location: "Building A - 1st Floor",
      locationType: "Residential",
      desc: "Blockwork and lintel installation inspection along grid lines A to F.",
      user: "arch_eng",
      refDrawings: ["BADYA-OCTOBER-SD-ARCH-001"],
      isDone: false,
      isArchived: false,
      action: "C",
      actionUpdatedBy: "dc_controller",
      actionUpdatedAt: now,
      sentAt: today,
      receivedDate: today,
      createdAt: now,
    },
  },
  // CPR
  {
    collection: "irs",
    item: {
      id: crypto.randomUUID(),
      uniqueId: crypto.randomUUID(),
      irNo: "BADYA-CON-BADYA-OCTOBER-CPR-001",
      serialNumber: 1,
      requestType: "CPR",
      isCPR: true,
      project: "BADYA-OCTOBER",
      department: "Civil",
      location: "Building A - Ground Floor",
      locationType: "Residential",
      category: "Slab",
      desc: "Concrete Pouring Clearance for Ground Floor Solid Slab (Est. Volume 280 m3 - C35).",
      user: "civil_eng",
      isDone: true,
      isArchived: false,
      action: "A",
      actionUpdatedBy: "dc_controller",
      actionUpdatedAt: now,
      sentAt: today,
      receivedDate: today,
      createdAt: now,
    },
  },
  {
    collection: "irs",
    item: {
      id: crypto.randomUUID(),
      uniqueId: crypto.randomUUID(),
      irNo: "BADYA-CON-BADYA-OCTOBER-CPR-002",
      serialNumber: 2,
      requestType: "CPR",
      isCPR: true,
      project: "BADYA-OCTOBER",
      department: "Civil",
      location: "Building B - Foundation",
      locationType: "Residential",
      category: "Raft",
      desc: "Pre-pour concrete inspection for Raft Foundation Zone B.",
      user: "civil_eng",
      isDone: false,
      isArchived: false,
      sentAt: today,
      receivedDate: today,
      createdAt: now,
    },
  },
  // TR
  {
    collection: "irs",
    item: {
      id: crypto.randomUUID(),
      uniqueId: crypto.randomUUID(),
      irNo: "BADYA-CON-BADYA-OCTOBER-TR-ST-001",
      serialNumber: 1,
      requestType: "TR",
      project: "BADYA-OCTOBER",
      department: "Civil",
      location: "Building A - Ground Floor",
      locationType: "Residential",
      category: "Concrete Cube Test",
      testAge: "7 Days",
      desc: "Compressive Strength Test Results for Concrete Cube Test at Building A Ground Floor 7 Days.",
      user: "dc_controller",
      isDone: true,
      isArchived: false,
      action: "A",
      actionUpdatedBy: "dc_controller",
      actionUpdatedAt: now,
      sentAt: today,
      receivedDate: today,
      createdAt: now,
    },
  },
  // Shop Drawings
  {
    collection: "shopdrawings",
    item: {
      id: crypto.randomUUID(),
      uniqueId: crypto.randomUUID(),
      sdNo: "BADYA-OCTOBER-SD-ST-001",
      serialNumber: 1,
      requestType: "SD",
      project: "BADYA-OCTOBER",
      department: "Civil",
      subject: "Ground Floor Columns & Retaining Wall Reinforcement",
      desc: "Complete rebar detail drawings for columns C1-C24 and peripheral retaining wall.",
      location: "Building A - Ground Floor",
      user: "civil_eng",
      isDone: true,
      isArchived: false,
      action: "A",
      sentAt: today,
      createdAt: now,
    },
  },
  {
    collection: "shopdrawings",
    item: {
      id: crypto.randomUUID(),
      uniqueId: crypto.randomUUID(),
      sdNo: "BADYA-OCTOBER-SD-ARCH-001",
      serialNumber: 1,
      requestType: "SD",
      project: "BADYA-OCTOBER",
      department: "ARCH",
      subject: "External Facade & Curtain Wall Detailing",
      desc: "Architectural detail submittal for aluminum composite panels and glazing.",
      location: "Building A - Elevation",
      user: "arch_eng",
      isDone: false,
      isArchived: false,
      sentAt: today,
      createdAt: now,
    },
  },
];

for (const { collection, item } of sampleDocs) {
  saveItem(collection, item);
  console.log(`- Document created: ${item.irNo || item.sdNo} (${item.requestType})`);
}

console.log("\nDemo data seeding completed successfully!");
