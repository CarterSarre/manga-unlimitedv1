const express = require("express");
const router = express.Router();
const featuredMangaController = require("../controllers/featured-manga-controller");

router.get("/featured", featuredMangaController.getAllFeaturedManga);

module.exports = router;
