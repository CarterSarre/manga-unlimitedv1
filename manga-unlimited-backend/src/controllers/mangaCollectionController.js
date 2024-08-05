const Manga = require("../models/manga");
const User = require("../models/user");
const MangaCollection = require("../models/mangaCollection");
const Sequelize = require("sequelize");

// Fetch all collected manga by a specific user
const getCollectedMangaByUser = async (req, res) => {
  const { userId } = req.params;

  // Checks if userId is provided
  if (!userId) {
    return res.status(400).json({ error: "User ID is required" });
  }

  try {
    // Find all collected manga IDs by the user
    const collectedMangaIds = await MangaCollection.findAll({
      where: { user_id: userId },
      attributes: ["manga_id"],
    });

    const mangaIds = collectedMangaIds.map((item) => item.manga_id);

    // Fetch the manga details for the collected manga IDs
    const collectedManga = await Manga.findAll({
      where: { manga_id: mangaIds },
    });

    // Respond with the collected manga details or a not found message
    if (collectedManga.length > 0) {
      res.status(200).json(collectedManga);
    } else {
      res.status(404).json({ message: "No manga collected by this user" });
    }
  } catch (error) {
    console.error("Error fetching collected manga:", error);
    res.status(500).json({ error: "Internal Server Error" });
  }
};

// Add a manga to a user's collection
const addMangaToCollection = async (req, res) => {
  const { userId, mangaId } = req.body;

  // Checks if both userId and mangaId are provided
  if (!userId || !mangaId) {
    return res.status(400).json({ error: "User ID and Manga ID are required" });
  }

  try {
    const user = await User.findByPk(userId);
    const manga = await Manga.findByPk(mangaId);

    // Checks if user and manga exist
    if (!user) {
      return res.status(404).json({ error: "User not found" });
    }

    if (!manga) {
      return res.status(404).json({ error: "Manga not found" });
    }

    // Add's manga to the user's collection
    await MangaCollection.create({ user_id: userId, manga_id: mangaId });

    res.status(201).json({ message: "Manga added to collection" });
  } catch (error) {
    console.error("Error adding manga to collection:", error);
    res.status(500).json({
      error: "Failed to add manga to collection",
      details: error.message,
    });
  }
};

// Remove a manga from a user's collection
const removeMangaFromCollection = async (req, res) => {
  const { userId, mangaId } = req.params;

  // Checks if both userId and mangaId are provided
  if (!userId || !mangaId) {
    return res.status(400).json({ error: "User ID and Manga ID are required" });
  }

  try {
    // Remove manga from the user's collection
    const result = await MangaCollection.destroy({
      where: { user_id: userId, manga_id: mangaId },
    });

    // Responds with a success or not found message
    if (result > 0) {
      res.status(200).json({ message: "Manga removed from collection" });
    } else {
      res.status(404).json({ message: "Manga not found in collection" });
    }
  } catch (error) {
    console.error("Error removing manga from collection:", error);
    res.status(500).json({ error: "Failed to remove manga from collection" });
  }
};

// Fetch collected manga by a user with optional filters
const getFilteredManga = async (req, res) => {
  const { userId } = req.params;
  const { genre, title, sortBy, sortOrder } = req.query;

  // Checks if userId is provided
  if (!userId) {
    return res.status(400).json({ error: "userId is required" });
  }

  try {
    // Finds all collected manga IDs by the user
    const collectedManga = await MangaCollection.findAll({
      where: { user_id: userId },
      attributes: ["manga_id"],
    });

    const mangaIds = collectedManga.map((item) => item.manga_id);

    // Respond with a not found message if no manga is collected
    if (mangaIds.length === 0) {
      return res
        .status(404)
        .json({ message: "No manga collected by this user" });
    }

    const filters = { manga_id: mangaIds };
    if (genre) filters.genre = { [Sequelize.Op.like]: `%${genre}%` };
    if (title) filters.title = { [Sequelize.Op.like]: `${title}%` };

    const sortOptions = [];
    if (sortBy) {
      const order =
        sortOrder && ["ASC", "DESC"].includes(sortOrder.toUpperCase())
          ? sortOrder.toUpperCase()
          : "ASC";
      sortOptions.push([sortBy, order]);
    }

    // Fetch the filtered manga details
    const manga = await Manga.findAll({
      where: filters,
      order: sortOptions.length ? sortOptions : undefined,
    });

    // Responds with the filtered manga details or a not found message
    if (manga.length > 0) {
      res.status(200).json(manga);
    } else {
      res
        .status(404)
        .json({ message: "No manga found with the specified filters" });
    }
  } catch (error) {
    console.error("Error fetching manga:", error);
    res.status(500).json({ error: "Failed to fetch manga" });
  }
};

module.exports = {
  getCollectedMangaByUser,
  addMangaToCollection,
  removeMangaFromCollection,
  getFilteredManga,
};
