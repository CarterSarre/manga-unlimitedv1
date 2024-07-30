// server.js

const express = require("express");
const cors = require("cors");
const bodyParser = require("body-parser");
const mangaRoutes = require("./routes/mangaRoutes");
const volumeCollectionRoutes = require("./routes/volumeCollectionRoutes");
const mangaCollectionRoutes = require("./routes/mangaCollectionRoutes");
const userRoutes = require("./routes/userRoutes");
const featuredMangaRoutes = require("./routes/featuredMangaRoutes");
const sequelize = require("./config/database");

const app = express();

app.use(bodyParser.json());
app.use(cors());
app.use("/api", mangaRoutes);
app.use("/api", mangaCollectionRoutes);
app.use("/api", volumeCollectionRoutes);
app.use("/api", userRoutes);
app.use("/api", featuredMangaRoutes);

const PORT = process.env.PORT || 3000;

// Sync database
sequelize
  .sync()
  .then(() => {
    console.log("Database synchronized");
    app.listen(PORT, () => {
      console.log(`Server is running on port ${PORT}`);
    });
  })
  .catch((err) => {
    console.error("Unable to connect to the database:", err);
  });
