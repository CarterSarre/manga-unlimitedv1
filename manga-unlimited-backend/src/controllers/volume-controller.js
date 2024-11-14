const Sequelize = require("sequelize");
const Volume = require("../models/volume-model");
const { validateCoverImageUrl } = require("../utils/validator");

/**
 * Get all volumes
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns JSON Array of volumes
 * @throws {Error} 500 - Internal Server Error
 */
const getAllVolume = async (req, res) => {
  try {
    const volume = await Volume.findAll();
    res.status(200).json(volume);
  } catch (error) {
    console.error("Error fetching volume:", error);
    res.status(500).json({ error: "Internal Server Error" });
  }
};

/**
 * Get a volume by ID
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns JSON Volume
 * @throws {Error} 500 - Internal Server Error
 */
const getVolumeById = async (req, res) => {
  const { id } = req.params;

  try {
    const volume = await Volume.findByPk(id);

    if (volume) {
      res.status(200).json(volume);
    } else {
      res.status(404).json({ message: "Volume not found" });
    }
  } catch (error) {
    console.error("Error fetching volume by ID: ", error);
    res.status(500).json({ error: "Internal Server Error" });
  }
};

/**
 * Get all volumes for a manga
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns JSON Array of volumes for a manga
 * @throws {Error} 500 - Internal Server Error
 */
const getAllVolumesByMangaId = async (req, res) => {
  const { id } = req.params;

  try {
    const volumes = await Volume.findAll({
      where: {
        manga_id: id,
      },
    });

    res.status(200).json(volumes);
  } catch (error) {
    console.error("Error fetching volumes by manga ID: ", error);
    res.status(500).json({ error: "Internal Server Error" });
  }
};

/**
 * Create a new volume
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns 201 - Successfully created volume
 * @throws {Error} 500 - Internal Server Error
 */
const createVolume = async (req, res) => {
  try {
    const { mangaId, title, author, genre, synopsis, publishDate, coverImage } =
      req.body;

    // Check if all required fields are present
    if (
      !mangaId ||
      !title ||
      !author ||
      !genre ||
      !synopsis ||
      !publishDate ||
      !coverImage
    ) {
      return res
        .status(400)
        .json({ error: "Please provide all required fields." });
    }

    const existingVolume = await Volume.findOne({
      where: { title, manga_id: mangaId },
    });

    // Check if a volume with the same title already exists for the manga
    if (existingVolume) {
      return res.status(400).json({
        error: "A volume with this title already exists for this manga.",
      });
    }

    // Check if the cover image URL is valid
    if (!validateCoverImageUrl(coverImage)) {
      return res.status(400).json({
        error: "Cover image URL must end with .jpg, .jpeg, or .png",
      });
    }

    // Create new volume record and return it
    const newVolume = await Volume.create({
      manga_id: mangaId,
      title,
      author,
      genre,
      synopsis,
      publish_Date: publishDate,
      cover_image: coverImage,
    });

    res.status(201).json(newVolume);
  } catch (error) {
    console.error("Error creating volume: ", error);
    res.status(500).json({ error: "Failed to create volume" });
  }
};

/**
 * Update an existing volume
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns 200 - Successfully updated volume
 * @throws {Error} 500 - Internal Server Error
 */
const updateVolume = async (req, res) => {
  const { id } = req.params;
  const { title, author, genre, synopsis, publish_Date, cover_image } =
    req.body;

  const existingVolume = await Volume.findOne({
    where: { title, manga_id: id },
  });

  // Check if a volume with the same title already exists for the manga
  if (existingVolume) {
    return res.status(400).json({
      error: "A volume with this title already exists for this manga.",
    });
  }

  try {
    const volume = await Volume.findByPk(id);

    if (volume) {
      volume.title = title || volume.title;
      volume.author = author || volume.author;
      volume.genre = genre || volume.genre;
      volume.synopsis = synopsis || volume.synopsis;
      volume.publish_Date = publish_Date || volume.publish_Date;
      volume.cover_image = cover_image || volume.cover_image;

      await volume.save();
      res.status(200).json(volume);
    } else {
      res.status(404).json({ message: "Volume not found" });
    }
  } catch (error) {
    console.error("Error updating volume:", error);
    res.status(500).json({ error: "Failed to update volume" });
  }
};

/**
 * Delete a volume
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns 200 - Successfully deleted volume
 * @throws {Error} 500 - Internal Server Error
 */
const deleteVolume = async (req, res) => {
  const { id } = req.params;

  try {
    const result = await Volume.destroy({
      where: { volume_id: id },
    });

    if (result > 0) {
      res.status(200).json({ message: "Volume deleted successfully" });
    } else {
      res.status(404).json({ message: "Volume not found" });
    }
  } catch (error) {
    console.error("Error deleting volume: ", error);
    res.status(500).json({ error: "Failed to delete volume" });
  }
};

// Export all functions
module.exports = {
  getAllVolume,
  getVolumeById,
  getAllVolumesByMangaId,
  createVolume,
  updateVolume,
  deleteVolume,
};
