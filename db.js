const mysql = require("mysql2/promise");

const pool = mysql.createPool({
  host: "localhost",
  user: "webuser",
  password: "WebPassword!",
  database: "travel_map",
  waitForConnections: true,
  connectionLimit: 5,
});

module.exports = pool;
