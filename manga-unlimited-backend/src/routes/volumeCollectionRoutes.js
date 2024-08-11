const express = require("express");
const router = express.Router();
const volumeCollectionController = require("../controllers/volumeCollectionController");

router.post(
  "/collection/volume",
  volumeCollectionController.addVolumeToCollection
);
router.delete(
  "/collection/volume/:userId/:volumeId",
  volumeCollectionController.removeVolumeFromCollection
);
router.get(
  "/collection/manga/:mangaId/:volume/:userId",
  volumeCollectionController.getMangaVolumesWithCollectionStatus
);

module.exports = router;
