// db.js
const sqlite3 = require('sqlite3').verbose();
const db = new sqlite3.Database('./dbt_system.db');

// Create basic tables for demo
db.serialize(() => {
  db.run(`CREATE TABLE IF NOT EXISTS beneficiaries (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT,
    aadhaar TEXT,
    caste TEXT,
    address TEXT,
    bank_account TEXT
  )`);

  db.run(`CREATE TABLE IF NOT EXISTS claims (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    beneficiary_id INTEGER,
    amount REAL,
    purpose TEXT,
    status TEXT DEFAULT 'Pending',
    FOREIGN KEY(beneficiary_id) REFERENCES beneficiaries(id)
  )`);
});

module.exports = db;

