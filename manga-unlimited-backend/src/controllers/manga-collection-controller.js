const Manga = require("../models/manga-model");
const User = require("../models/user-model");
const MangaCollection = require("../models/manga-collection-model");
const Sequelize = require("sequelize");

// Fetch all collected manga by a specific user
const getCollectedMangaByUser = async (req, res) => {
  const { userId } = req.params;

  // Checks if userId is provided
  if (!userId) {
    return res.status(400).json({ error: "User ID is required" });
  }

  try {
    // Fetch collected manga details for the user
    const collectedManga = await MangaCollection.findAll({
      where: { user_id: userId },
      include: [
        {
          model: Manga,
          attributes: ["manga_id", "title", "author", "cover_image"],
        },
      ],
    });

    // Respond with the collected manga details or a not found message
    if (collectedManga.length > 0) {
      res.status(200).json(collectedManga.map((item) => item.Manga));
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
  const { userId, mangaId } = req.params;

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

// Check if a manga is in the user's collection
const isMangaInCollection = async (req, res) => {
  const { userId, mangaId } = req.params;

  if (!userId || !mangaId) {
    return res.status(400).json({ error: "User ID and Manga ID are required" });
  }

  try {
    const result = await MangaCollection.findOne({
      where: { user_id: userId, manga_id: mangaId },
    });

    if (result) {
      res.status(200).json({ status: "success", inCollection: true });
    } else {
      res.status(200).json({ status: "success", inCollection: false });
    }
  } catch (error) {
    console.error("Error checking manga collection:", error);
    res.status(500).json({ error: "Internal Server Error" });
  }
};

// Fetch collected manga by a user with optional filters
const getFilteredMangaCollection = async (req, res) => {
  const { genre, title, sortBy, sortOrder, page = 1, limit = 8 } = req.query;
  const { userId } = req.params;

  if (!userId) {
    return res.status(400).json({ error: "User ID is required" });
  }

  try {
    const collectedMangaIds = await MangaCollection.findAll({
      where: { user_id: userId },
      attributes: ["manga_id"],
    });

    const mangaIds = collectedMangaIds.map((item) => item.manga_id);

    const filters = {};
    if (genre) filters.genre = { [Sequelize.Op.like]: `%${genre}%` };
    if (title) filters.title = { [Sequelize.Op.like]: `${title}%` };

    let sortOptions;
    switch (sortBy) {
      case "title-asc":
        sortOptions = [["title", "ASC"]];
        break;
      case "title-desc":
        sortOptions = [["title", "DESC"]];
        break;
      case "publish-date-newest":
        sortOptions = [["publish_Date", "DESC"]];
        break;
      case "publish-date-oldest":
        sortOptions = [["publish_Date", "ASC"]];
        break;
      case "rating-high-to-low":
        sortOptions = [["rating", "DESC"]];
        break;
      case "rating-low-to-high":
        sortOptions = [["rating", "ASC"]];
        break;
      default:
        sortOptions = [["title", "ASC"]];
        break;
    }

    const offset = (page - 1) * limit;

    const { count, rows } = await Manga.findAndCountAll({
      where: {
        manga_id: mangaIds,
        ...filters,
      },
      order: sortOptions.length ? sortOptions : undefined,
      limit: parseInt(limit, 10),
      offset: parseInt(offset, 10),
    });

    const totalPages = Math.ceil(count / limit);

    res.status(200).json({
      manga: rows,
      totalPages,
    });
  } catch (error) {
    console.error("Error fetching user's manga collection:", error);
    res.status(500).json({ error: "Failed to fetch user's manga collection" });
  }
};

module.exports = {
  getCollectedMangaByUser,
  addMangaToCollection,
  removeMangaFromCollection,
  isMangaInCollection,
  getFilteredMangaCollection,
};
