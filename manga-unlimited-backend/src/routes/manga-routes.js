const express = require("express");
const router = express.Router();
const mangaController = require("../controllers/manga-controller");

// Routes for manga
router.get("/manga", mangaController.getAllManga);
router.get("/manga/:id", mangaController.getMangaById);
router.post("/manga", mangaController.createManga);
router.put("/manga/:id", mangaController.updateManga);
router.delete("/manga/:id", mangaController.deleteManga);
router.get("/browse", mangaController.getFilteredManga);
router.get("/search", mangaController.searchManga);

module.exports = router;
