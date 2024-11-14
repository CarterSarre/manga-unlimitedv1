const Volume = require("../models/volume-model");
const VolumeCollection = require("../models/volumecollection-model");

/**
 * Add a volume to a user's collection
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns 201 - Successfully added volume to collection
 * @throws {Error} 500 - Internal Server Error
 */
const addVolumeToCollection = async (req, res) => {
  const { userId, volumeId } = req.params;

  // Check if user ID and volume ID are present
  if (!userId || !volumeId) {
    return res
      .status(400)
      .json({ error: "User ID and Volume ID are required" });
  }

  try {
    const volume = await Volume.findByPk(volumeId); // Find volume by ID

    // Check if volume exists
    if (!volume) {
      return res.status(404).json({ error: "Volume not found" });
    }

    // Get the ID of the manga associated with the volume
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

/**
 * Remove a volume from a user's collection
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns 200 - Successfully removed volume from collection
 * @throws {Error} 500 - Internal Server Error
 */
const removeVolumeFromCollection = async (req, res) => {
  const { userId, volumeId } = req.params;

  // Check if user ID and volume ID are present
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

/**
 * Get the status of a volume in a user's collection
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns JSON Object of volume status and whether it is in the collection
 * @throws {Error} 500 - Internal Server Error
 */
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

/**
 * Update the status of a volume in a user's collection
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns 200 - Successfully updated volume status
 * @throws {Error} 500 - Internal Server Error
 */
const updateVolumeStatusInCollection = async (req, res) => {
  const { userId, volumeId } = req.params;
  const { status } = req.body;

  // Check if user ID, volume ID, and status are present
  if (!userId || !volumeId || !status) {
    return res
      .status(400)
      .json({ error: "User ID, Volume ID, and Status are required" });
  }

  // Check if the status is valid
  if (!["reading", "read", "plan to read"].includes(status)) {
    return res.status(400).json({ error: "Invalid status provided" });
  }

  try {
    const existingEntry = await VolumeCollection.findOne({
      where: { user_id: userId, volume_id: volumeId },
    });

    // Check if the volume is already in the collection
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

/**
 * Check if a volume is in a user's collection
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns 200 - Successfully checked if volume is in collection
 * @throws {Error} 500 - Internal Server Error
 */
const isVolumeInCollection = async (req, res) => {
  const { userId, volumeId } = req.params;

  // Check if user ID and volume ID are present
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

/**
 * Get all volumes for a manga that a user has collected
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns JSON Array of volumes for a manga that a user has collected
 * @throws {Error} 500 - Internal Server Error
 */
const getMangaVolumesWithCollectionStatus = async (req, res) => {
  const { userId, mangaId } = req.params;

  if (!userId || !mangaId) {
    return res.status(400).json({ error: "User ID and Manga ID are required" });
  }

  try {
    const volumes = await Volume.findAll({ where: { manga_id: mangaId } });

    // Fetch collected volumes by the user for the specified manga ID
    const collectedVolumeIds = await VolumeCollection.findAll({
      where: { user_id: userId, manga_id: mangaId },
      attributes: ["volume_id"],
    });

    // Create a set of collected volume IDs to check if a volume is in the collection
    const collectedVolumeIdsSet = new Set(
      collectedVolumeIds.map((item) => item.volume_id)
    );

    // Map volumes to include the isCollected status and the volume ID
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

/**
 * Delete all volumes for a manga that a user has collected
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns 200 - Successfully deleted all volumes for a manga
 * @throws {Error} 500 - Internal Server Error
 */
const deleteAllVolumesForManga = async (req, res) => {
  const { userId, mangaId } = req.params;

  // Check if user ID and manga ID are present
  if (!userId || !mangaId) {
    return res.status(400).json({ error: "User ID and Manga ID are required" });
  }

  try {
    const volumes = await Volume.findAll({ where: { manga_id: mangaId } });

    // Check if there are no volumes for the specified manga
    if (volumes.length === 0) {
      return res.status(404).json({ error: "No volumes found for this manga" });
    }

    // Get the IDs of the volumes for the specified manga
    const volumeIds = volumes.map((volume) => volume.volume_id);

    // Delete all volumes for the specified manga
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

// Export all functions
module.exports = {
  addVolumeToCollection,
  removeVolumeFromCollection,
  getVolumeStatusInCollection,
  updateVolumeStatusInCollection,
  isVolumeInCollection,
  getMangaVolumesWithCollectionStatus,
  deleteAllVolumesForManga,
};
