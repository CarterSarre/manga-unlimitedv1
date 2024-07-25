const Manga = require("../models/manga");
const User = require("../models/user");
const MangaCollection = require("../models/mangaCollection");
const Sequelize = require("sequelize");

const getCollectedMangaByUser = async (req, res) => {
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

    const collectedManga = await Manga.findAll({
      where: { manga_id: mangaIds },
    });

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

const addMangaToCollection = async (req, res) => {
  const { userId, mangaId } = req.body;

  if (!userId || !mangaId) {
    return res.status(400).json({ error: "User ID and Manga ID are required" });
  }

  try {
    const user = await User.findByPk(userId);
    const manga = await Manga.findByPk(mangaId);

    if (!user) {
      return res.status(404).json({ error: "User not found" });
    }

    if (!manga) {
      return res.status(404).json({ error: "Manga not found" });
    }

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

const removeMangaFromCollection = async (req, res) => {
  const { userId, mangaId } = req.params;

  if (!userId || !mangaId) {
    return res.status(400).json({ error: "User ID and Manga ID are required" });
  }

  try {
    const result = await MangaCollection.destroy({
      where: { user_id: userId, manga_id: mangaId },
    });

    // Returns a status code and message based on if the manga is in the user collection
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

const getFilteredManga = async (req, res) => {
  const { userId } = req.params;
  const { genre, title, sortBy, sortOrder } = req.query;

  if (!userId) {
    return res.status(400).json({ error: "userId is required" });
  }

  try {
    // Fetch collected manga IDs for the user
    const collectedManga = await MangaCollection.findAll({
      where: { user_id: userId },
      attributes: ["manga_id"],
    });

    const mangaIds = collectedManga.map((item) => item.manga_id);

    // Checks if the user has any manga in their collection nad returns a message if they don't
    if (mangaIds.length === 0) {
      return res
        .status(404)
        .json({ message: "No manga collected by this user" });
    }

    // Construct filters
    const filters = { manga_id: mangaIds };
    if (genre) filters.genre = { [Sequelize.Op.like]: `%${genre}%` };
    if (title) filters.title = { [Sequelize.Op.like]: `${title}%` };

    // Construct sorting options
    const sortOptions = [];
    if (sortBy) {
      const order =
        sortOrder && ["ASC", "DESC"].includes(sortOrder.toUpperCase())
          ? sortOrder.toUpperCase()
          : "ASC";
      sortOptions.push([sortBy, order]);
    }

    // Fetch filtered and sorted manga from user's collection
    const manga = await Manga.findAll({
      where: filters,
      order: sortOptions.length ? sortOptions : undefined,
    });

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
