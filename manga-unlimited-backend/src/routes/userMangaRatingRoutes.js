const express = require("express");
const router = express.Router();
const userMangaRatingController = require("../controllers/userMangaRatingController");

router.get(
  "/manga/:mangaId/rating/:userId",
  userMangaRatingController.getRating
);

router.put(
  "/manga/:mangaId/rating/:userId",
  userMangaRatingController.addOrUpdateRating
);

router.delete(
  "/manga/:mangaId/rating/:userId",
  userMangaRatingController.deleteRating
);

module.exports = router;
