const express = require("express");
const router = express.Router();
const mangaController = require("../controllers/mangaController");

router.get("/manga", mangaController.getAllManga);
router.get("/manga/:id", mangaController.getMangaById);
router.post("/manga", mangaController.createManga);
router.put("/manga/:id", mangaController.updateManga);
router.delete("/manga/:id", mangaController.deleteManga);
router.get("/browse", mangaController.getFilteredManga);
router.get("/search", mangaController.searchManga);
router.get("/manga/:title", mangaController.getMangaByTitle);

module.exports = router;
