const express = require("express");
const router = express.Router();
const featuredMangaController = require("../controllers/featuredMangaController");

router.get("/featured", featuredMangaController.getAllFeaturedManga);

module.exports = router;
