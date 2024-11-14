const express = require("express");
const router = express.Router();
const VolumeController = require("../controllers/volume-controller");

// Routes for volume
router.get("/volume", VolumeController.getAllVolume);
router.get("/volume/:id", VolumeController.getVolumeById);
router.get("/volume/manga/:id", VolumeController.getAllVolumesByMangaId);
router.post("/volume", VolumeController.createVolume);
router.put("/volume/:id", VolumeController.updateVolume);
router.delete("/volume/:id", VolumeController.deleteVolume);

module.exports = router;
