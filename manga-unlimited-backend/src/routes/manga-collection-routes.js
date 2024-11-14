const express = require("express");
const router = express.Router();
const mangaCollectionController = require("../controllers/manga-collection-controller");

// Routes for manga collection
router.post(
  "/collection/:userId/:mangaId",
  mangaCollectionController.addMangaToCollection
);
router.delete(
  "/collection/:userId/:mangaId",
  mangaCollectionController.removeMangaFromCollection
);
router.get(
  "/collection/:userId/:mangaId",
  mangaCollectionController.isMangaInCollection
);
router.get(
  "/collection/:userId",
  mangaCollectionController.getFilteredMangaCollection
);

module.exports = router;
