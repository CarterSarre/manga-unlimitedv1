const Volume = require("../models/volume-model");
const VolumeCollection = require("../models/volumecollection-model");

const addVolumeToCollection = async (req, res) => {
  const { userId, volumeId } = req.params;

  if (!userId || !volumeId) {
    return res
      .status(400)
      .json({ error: "User ID and Volume ID are required" });
  }

  try {
    const volume = await Volume.findByPk(volumeId);
    if (!volume) {
      return res.status(404).json({ error: "Volume not found" });
    }

    const { manga_id: mangaId } = volume;
    await VolumeCollection.create({
      user_id: userId,
      volume_id: volumeId,
      manga_id: mangaId,
    });

    res.status(201).json({ message: "Volume added to collection" });
  } catch (error) {
    console.error("Error adding volume to collection:", error);
    res.status(500).json({ error: "Failed to add volume to collection" });
  }
};

const removeVolumeFromCollection = async (req, res) => {
  const { userId, volumeId } = req.params;

  if (!userId || !volumeId) {
    return res
      .status(400)
      .json({ error: "User ID and Volume ID are required" });
  }

  try {
    const result = await VolumeCollection.destroy({
      where: { user_id: userId, volume_id: volumeId },
    });

    if (result) {
      res.status(200).json({ message: "Volume removed from collection" });
    } else {
      res.status(404).json({ message: "Volume not found in collection" });
    }
  } catch (error) {
    console.error("Error removing volume from collection:", error);
    res.status(500).json({ error: "Failed to remove volume from collection" });
  }
};

const getVolumeStatusInCollection = async (req, res) => {
  const { userId, volumeId } = req.params;

  try {
    const collectionItem = await VolumeCollection.findOne({
      where: {
        user_id: userId,
        volume_id: volumeId,
      },
      attributes: ["status"],
    });

    if (collectionItem) {
      res
        .status(200)
        .json({ status: collectionItem.status, inCollection: true });
    } else {
      res.status(200).json({ status: null, inCollection: false });
    }
  } catch (error) {
    console.error("Error fetching volume status:", error);
    res.status(500).json({ error: "Failed to fetch volume status" });
  }
};

const updateVolumeStatusInCollection = async (req, res) => {
  const { userId, volumeId } = req.params;
  const { status } = req.body;

  if (!userId || !volumeId || !status) {
    return res
      .status(400)
      .json({ error: "User ID, Volume ID, and Status are required" });
  }

  if (!["reading", "read", "plan to read"].includes(status)) {
    return res.status(400).json({ error: "Invalid status provided" });
  }

  try {
    const existingEntry = await VolumeCollection.findOne({
      where: { user_id: userId, volume_id: volumeId },
    });

    if (!existingEntry) {
      return res.status(404).json({ error: "Volume not found in collection" });
    }

    existingEntry.status = status;
    await existingEntry.save();

    res.status(200).json({ message: "Volume status updated" });
  } catch (error) {
    console.error("Error updating volume status in collection:", error);
    res.status(500).json({ error: "Failed to update volume status" });
  }
};

const isVolumeInCollection = async (req, res) => {
  const { userId, volumeId } = req.params;

  if (!userId || !volumeId) {
    return res
      .status(400)
      .json({ error: "User ID and Volume ID are required" });
  }

  try {
    const result = await VolumeCollection.findOne({
      where: { user_id: userId, volume_id: volumeId },
    });

    if (result) {
      res.status(200).json({ status: "success", inCollection: true });
    } else {
      res.status(200).json({ status: "success", inCollection: false });
    }
  } catch (error) {
    console.error("Error checking volume collection:", error);
    res.status(500).json({ error: "Internal Server Error" });
  }
};

const getMangaVolumesWithCollectionStatus = async (req, res) => {
  const { userId, mangaId } = req.params;

  if (!userId || !mangaId) {
    return res.status(400).json({ error: "User ID and Manga ID are required" });
  }

  try {
    // Fetch all volumes for the specified manga
    const volumes = await Volume.findAll({ where: { manga_id: mangaId } });

    // Fetch collected volumes by the user for the specified manga
    const collectedVolumeIds = await VolumeCollection.findAll({
      where: { user_id: userId, manga_id: mangaId },
      attributes: ["volume_id"],
    });

    // Create a set of collected volume IDs
    const collectedVolumeIdsSet = new Set(
      collectedVolumeIds.map((item) => item.volume_id)
    );

    // Map volumes to include the isCollected status
    const volumesWithStatus = volumes.map((volume) => ({
      ...volume.toJSON(),
      isCollected: collectedVolumeIdsSet.has(volume.volume_id),
    }));

    res.status(200).json(volumesWithStatus);
  } catch (error) {
    console.error(
      "Error fetching manga volumes with collection status:",
      error.message
    );
    res.status(500).json({ error: "Failed to fetch manga volumes" });
  }
};

const deleteAllVolumesForManga = async (req, res) => {
  const { userId, mangaId } = req.params;

  if (!userId || !mangaId) {
    return res.status(400).json({ error: "User ID and Manga ID are required" });
  }

  try {
    const volumes = await Volume.findAll({ where: { manga_id: mangaId } });

    if (volumes.length === 0) {
      return res.status(404).json({ error: "No volumes found for this manga" });
    }

    const volumeIds = volumes.map((volume) => volume.volume_id);

    await VolumeCollection.destroy({
      where: {
        user_id: userId,
        volume_id: volumeIds,
      },
    });

    res.status(200).json({
      message: "All collected volumes for the manga have been removed",
    });
  } catch (error) {
    console.error("Error removing volumes from collection:", error);
    res.status(500).json({ error: "Failed to remove volumes from collection" });
  }
};

module.exports = {
  addVolumeToCollection,
  removeVolumeFromCollection,
  getVolumeStatusInCollection,
  updateVolumeStatusInCollection,
  isVolumeInCollection,
  getMangaVolumesWithCollectionStatus,
  deleteAllVolumesForManga,
};
