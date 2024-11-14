const express = require("express");
const router = express.Router();
const volumeCollectionController = require("../controllers/volume-collection-controller");

// Routes for volume collection
router.post(
  "/collection/volume/:userId/:volumeId",
  volumeCollectionController.addVolumeToCollection
);
router.delete(
  "/collection/volume/:userId/:volumeId",
  volumeCollectionController.removeVolumeFromCollection
);
router.get(
  "/collection/:userId/:volumeId/status",
  volumeCollectionController.getVolumeStatusInCollection
);
router.put(
  "/collection/:userId/:volumeId/status",
  volumeCollectionController.updateVolumeStatusInCollection
);
router.get(
  "/collection/volume/:userId/:volumeId",
  volumeCollectionController.isVolumeInCollection
);
router.get(
  "/collection/manga/:mangaId/volume/:userId",
  volumeCollectionController.getMangaVolumesWithCollectionStatus
);
router.delete(
  "/collection/manga/:mangaId/user/:userId/volumes",
  volumeCollectionController.deleteAllVolumesForManga
);

module.exports = router;
