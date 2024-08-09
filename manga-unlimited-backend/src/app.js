const express = require("express");
const cors = require("cors");
const morgan = require("morgan");
const helmet = require("helmet");
const session = require("express-session");
const compression = require("compression");
const rateLimit = require("express-rate-limit");
const bodyParser = require("body-parser");
const mangaRoutes = require("./routes/mangaRoutes");
const volumeCollectionRoutes = require("./routes/volumeCollectionRoutes");
const mangaCollectionRoutes = require("./routes/mangaCollectionRoutes");
const userRoutes = require("./routes/userRoutes");
const featuredMangaRoutes = require("./routes/featuredMangaRoutes");
const sequelize = require("./config/database");

const app = express();
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 100,
});

app.use(bodyParser.json());
app.use(cors());
app.use(morgan("dev"));
app.use(helmet());
app.use(compression());
//app.use(limiter);
app.use(
  session({
    secret: process.env.JWT_SECRET,
    resave: false,
    saveUninitialized: true,
    cookie: { secure: false },
  })
);

app.use("/api", mangaRoutes);
app.use("/api", mangaCollectionRoutes);
app.use("/api", volumeCollectionRoutes);
app.use("/api", userRoutes);
app.use("/api", featuredMangaRoutes);

const PORT = process.env.PORT || 3000;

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
