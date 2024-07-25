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
  "/collection/volume/:userId/:mangaId",
  volumeCollectionController.getMangaVolumesWithCollectionStatus
);

module.exports = router;
