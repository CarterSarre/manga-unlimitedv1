// src/app.js
const express = require('express');
const app = express();
const port = process.env.PORT || 3000;
const db = require('./config/database'); // Ensure this path is correct

// Middleware
app.use(express.json());

// Routes
app.get('/', (req, res) => {
    const sql = 'SELECT * FROM manga';
    db.query(sql, (err, results) => {
        if (err) {
            console.error('Query error:', err);
            return res.status(500).send('Error executing query');
        }
        res.json(results); // Send the results as JSON
    });
});

// Start the server
app.listen(port, () => {
    console.log(`Server running on port ${port}`);
});
