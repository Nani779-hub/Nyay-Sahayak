// server.js
const express = require('express');
const bodyParser = require('body-parser');
const cors = require('cors');
const db = require('./db');

const app = express();
app.use(cors());
app.use(bodyParser.json());

// Add a beneficiary
app.post('/api/beneficiaries', (req, res) => {
  const { name, aadhaar, caste, address, bank_account } = req.body;
  db.run(
    `INSERT INTO beneficiaries (name, aadhaar, caste, address, bank_account) VALUES (?, ?, ?, ?, ?)`,
    [name, aadhaar, caste, address, bank_account],
    function (err) {
      if (err) return res.status(400).json({ error: err.message });
      res.json({ id: this.lastID });
    }
  );
});

// Get all beneficiaries
app.get('/api/beneficiaries', (req, res) => {
  db.all(`SELECT * FROM beneficiaries`, [], (err, rows) => {
    if (err) return res.status(400).json({ error: err.message });
    res.json(rows);
  });
});

// Add a claim
app.post('/api/claims', (req, res) => {
  const { beneficiary_id, amount, purpose } = req.body;
  db.run(
    `INSERT INTO claims (beneficiary_id, amount, purpose) VALUES (?, ?, ?)`,
    [beneficiary_id, amount, purpose],
    function (err) {
      if (err) return res.status(400).json({ error: err.message });
      res.json({ id: this.lastID });
    }
  );
});

// Get all claims
app.get('/api/claims', (req, res) => {
  db.all(`SELECT * FROM claims`, [], (err, rows) => {
    if (err) return res.status(400).json({ error: err.message });
    res.json(rows);
  });
});

// Start server
const PORT = 4000;
app.listen(PORT, () => console.log(`✅ Server running on http://localhost:${PORT}`));

