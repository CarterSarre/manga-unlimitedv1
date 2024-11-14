const express = require("express");
const router = express.Router();
const userVolumeRatingController = require("../controllers/user-volume-rating-controller");

// Routes for user volume rating
router.get(
  "/volume/:volumeId/rating/:userId",
  userVolumeRatingController.getRating
);
router.put(
  "/volume/:volumeId/rating/:userId",
  userVolumeRatingController.addOrUpdateRating
);
router.delete(
  "/volume/:volumeId/rating/:userId",
  userVolumeRatingController.deleteRating
);

module.exports = router;
