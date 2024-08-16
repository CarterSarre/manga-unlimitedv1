const Sequelize = require("sequelize");
const Volume = require("../models/volume-model");
const { validateCoverImageUrl } = require("../utils/validator");

// Fetch all volume records from the database
const getAllVolume = async (req, res) => {
  try {
    const volume = await Volume.findAll();
    res.status(200).json(volume);
  } catch (error) {
    console.error("Error fetching volume:", error);
    res.status(500).json({ error: "Internal Server Error" });
  }
};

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

// Fetch all volume records from the manga id
const getAllVolumesByMangaId = async (req, res) => {
  const { id } = req.params;

  try {
    const volumes = await Volume.findAll({
      where: {
        manga_id: id,
      },
    });

    if (volumes.length > 0) {
      res.status(200).json(volumes);
    } else {
      res.status(404).json({ message: "No volumes found for this manga" });
    }
  } catch (error) {
    console.error("Error fetching volumes by manga ID: ", error);
    res.status(500).json({ error: "Internal Server Error" });
  }
};
// Create a new volume record
const createVolume = async (req, res) => {
  try {
    const { mangaId, title, author, genre, synopsis, publishDate, coverImage } =
      req.body;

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

    if (!validateCoverImageUrl(coverImage)) {
      return res.status(400).json({
        error: "Cover image URL must end with .jpg, .jpeg, or .png",
      });
    }

    // Create new volume record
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

// Update an existing volume record
const updateVolume = async (req, res) => {
  const { id } = req.params;
  const { title, author, genre, synopsis, publish_Date, cover_image, rating } =
    req.body;

  try {
    const volume = await Volume.findByPk(id);

    if (volume) {
      // Update volume details
      volume.title = title || volume.title;
      volume.author = author || volume.author;
      volume.genre = genre || volume.genre;
      volume.synopsis = synopsis || volume.synopsis;
      volume.publish_Date = publish_Date || volume.publish_Date;
      volume.cover_image = cover_image || volume.cover_image;
      volume.rating = rating || volume.rating;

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

// Delete a volume record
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

module.exports = {
  getAllVolume,
  getVolumeById,
  getAllVolumesByMangaId,
  createVolume,
  updateVolume,
  deleteVolume,
};
