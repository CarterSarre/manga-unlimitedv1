const express = require("express");
const router = express.Router();
const featuredMangaController = require("../controllers/featured-manga-controller");

// Routes for featured manga
router.get("/featured", featuredMangaController.getAllFeaturedManga);
router.put("/edit-featured-manga", featuredMangaController.updateFeaturedManga);

module.exports = router;
