const express = require("express");
const cors = require("cors");
const morgan = require("morgan");
const helmet = require("helmet");
const session = require("express-session");
const compression = require("compression");
const bodyParser = require("body-parser");
const userRoutes = require("./routes/user-routes");
const featuredMangaRoutes = require("./routes/featured-manga-routes");
const mangaRoutes = require("./routes/manga-routes");
const volumeRoutes = require("./routes/volume-routes");
const mangaCollectionRoutes = require("./routes/manga-collection-routes");
const volumeCollectionRoutes = require("./routes/volume-collection-routes");
const mangaCommentRoutes = require("./routes/manga-comment-routes");
const volumeCommentRoutes = require("./routes/volume-comment-routes");
const userMangaRatingRoutes = require("./routes/user-manga-rating-routes");
const userVolumeRatingRoutes = require("./routes/user-volume-rating-routes");
const forumRoutes = require("./routes/forum-routes");
const forumCommentRoutes = require("./routes/forum-comment-routes");
const sequelize = require("./config/database");

const app = express();

// Set up middleware
app.use(bodyParser.json());
app.use(cors());
app.use(morgan("dev"));
app.use(helmet());
app.use(compression());
app.use(
  session({
    secret: process.env.JWT_SECRET,
    resave: false,
    saveUninitialized: true,
    cookie: { secure: false },
  })
);

// Set up routes
app.use("/api", mangaRoutes);
app.use("/api", mangaCommentRoutes);
app.use("/api", volumeCommentRoutes);
app.use("/api", volumeRoutes);
app.use("/api", mangaCollectionRoutes);
app.use("/api", volumeCollectionRoutes);
app.use("/api", userRoutes);
app.use("/api", userMangaRatingRoutes);
app.use("/api", userVolumeRatingRoutes);
app.use("/api", featuredMangaRoutes);
app.use("/api", forumRoutes);
app.use("/api", forumCommentRoutes);

const PORT = process.env.PORT || 3000;

// Connect to the database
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
