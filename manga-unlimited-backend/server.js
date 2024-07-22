const express = require("express");
const sql = require("mssql");

const app = express();

var config = {
    server: 'DESKTOP-RSE28TH\\SQLEXPRESS', 
    database: 'MangaUnlimitedDB',
    options: {
      trustedConnection: true
    }
};


sql.connect(config, err => {
    if (err) {
        throw err;
    }
    console.log("Connection Successful!");
});

app.get("/", (request, response) => {
    // Execute a SELECT query
    new sql.Request().query("SELECT * FROM manga", (err, result) => {
        if (err) {
            console.error("Error executing query:", err);
        } else {
            response.send(result.recordset); // Send query result as response
            console.dir(result.recordset);
        }
    });
});

app.listen(3000, () => {
    console.log("Listening on port 3000...");
});