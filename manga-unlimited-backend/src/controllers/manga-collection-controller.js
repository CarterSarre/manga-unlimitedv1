const Manga = require("../models/manga-model");
const User = require("../models/user-model");
const MangaCollection = require("../models/manga-collection-model");
const Sequelize = require("sequelize");

const getCollectedMangaByUser = async (req, res) => {
  const { userId } = req.params;

  if (!userId) {
    return res.status(400).json({ error: "User ID is required" });
  }

  try {
    const collectedManga = await MangaCollection.findAll({
      where: { user_id: userId },
      include: [
        {
          model: Manga,
          attributes: ["manga_id", "title", "author", "cover_image"],
        },
      ],
    });

    if (collectedManga.length > 0) {
      res.status(200).json(collectedManga.map((item) => item.Manga));
    } else {
      res.status(404).json({ message: "No manga collected by this user" });
    }
  } catch (error) {
    console.error("Error fetching collected manga:", error);
    res.status(500).json({
      error:
        "An error has occurred while fetching all manga collected by user.",
    });
  }
};

const addMangaToCollection = async (req, res) => {
  const { userId, mangaId } = req.params;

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
      error: "An error has occurred while adding manga to user collection.",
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

    if (result > 0) {
      res.status(200).json({ message: "Manga removed from collection" });
    } else {
      res.status(404).json({ message: "Manga not found in collection" });
    }
  } catch (error) {
    console.error("Error removing manga from collection:", error);
    res.status(500).json({
      error: "An error has occurred while removing manga from user collection.",
    });
  }
};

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
    res.status(500).json({
      error:
        "An error has occurred while checking if manga is in user collection.",
    });
  }
};

const getFilteredMangaCollection = async (req, res) => {
  const { genre, title, sortBy, page = 1, limit = 8 } = req.query;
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
    res.status(500).json({
      error:
        "An error has occurred while fetching filtered manga in user collection.",
    });
  }
};

module.exports = {
  getCollectedMangaByUser,
  addMangaToCollection,
  removeMangaFromCollection,
  isMangaInCollection,
  getFilteredMangaCollection,
};
