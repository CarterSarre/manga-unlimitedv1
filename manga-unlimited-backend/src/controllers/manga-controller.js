const Sequelize = require("sequelize");
const Manga = require("../models/manga-model");
const Volume = require("../models/volume-model");
const { validateCoverImageUrl } = require("../utils/validator");

const getAllManga = async (req, res) => {
  try {
    const manga = await Manga.findAll();
    res.status(200).json(manga);
  } catch (error) {
    console.error("Error fetching manga:", error);
    res
      .status(500)
      .json({ error: "An error has occurred when fetching all manga." });
  }
};

const getMangaById = async (req, res) => {
  const { id } = req.params;

  try {
    const manga = await Manga.findByPk(id);

    if (manga) {
      res.status(200).json(manga);
    } else {
      res.status(404).json({ message: "Manga not found" });
    }
  } catch (error) {
    console.error("Error fetching manga by ID: ", error);
    res
      .status(500)
      .json({ error: "An error has occurred when fetching for manga by id." });
  }
};

const createManga = async (req, res) => {
  try {
    const { title, author, genre, synopsis, publishDate, coverImage } =
      req.body;

    if (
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

    const manga = await Manga.create({
      title,
      author,
      genre,
      synopsis,
      publish_Date: publishDate,
      cover_image: coverImage,
    });

    res.status(201).json({ message: "Manga created successfully!", manga });
  } catch (error) {
    console.error("Error creating manga: ", error);
    res
      .status(500)
      .json({ error: "An error has occurred when creating a manga" });
  }
};

const updateManga = async (req, res) => {
  const { id } = req.params;
  const { title, author, genre, synopsis, publish_Date, cover_image } =
    req.body;

  try {
    const manga = await Manga.findByPk(id);

    if (manga) {
      manga.title = title || manga.title;
      manga.author = author || manga.author;
      manga.genre = genre || manga.genre;
      manga.synopsis = synopsis || manga.synopsis;
      manga.publish_Date = publish_Date || manga.publish_Date;
      manga.cover_image = cover_image || manga.cover_image;

      await manga.save();
      res.status(200).json(manga);
    } else {
      res.status(404).json({ message: "Manga not found" });
    }
  } catch (error) {
    console.error("Error updating manga:", error);
    res
      .status(500)
      .json({ error: "An error has occurred when updating manga." });
  }
};

const deleteManga = async (req, res) => {
  const { id } = req.params;

  try {
    const result = await Manga.destroy({
      where: { manga_id: id },
      include: [
        {
          model: Volume,
          required: true,
        },
      ],
    });

    if (result > 0) {
      res.status(200).json({ message: "Manga deleted successfully" });
    } else {
      res.status(404).json({ message: "Manga not found" });
    }
  } catch (error) {
    console.error("Error deleting manga: ", error);
    res
      .status(500)
      .json({ error: "An error has occurred when deleting manga." });
  }
};

const getFilteredManga = async (req, res) => {
  const { genre, title, sortBy, page = 1, limit = 8 } = req.query;

  try {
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
      where: filters,
      order: sortOptions,
      limit: parseInt(limit, 10),
      offset: parseInt(offset, 10),
    });

    const totalPages = Math.ceil(count / limit);

    res.status(200).json({
      manga: rows,
      totalPages,
    });
  } catch (error) {
    console.error("Error fetching manga:", error);
    res
      .status(500)
      .json({
        error: "An error has occurred when fetching manga using filters.",
      });
  }
};

const searchManga = async (req, res) => {
  try {
    const query = req.query.title.toLowerCase();
    const results = await Manga.findAll({
      where: {
        title: {
          [Sequelize.Op.like]: `${query}%`,
        },
      },
      limit: 5,
    });
    res.json(results);
  } catch (error) {
    console.error("Error searching for manga: ", error);
    res
      .status(500)
      .json({ error: "An error has occured when searching for manga." });
  }
};

module.exports = {
  getAllManga,
  getMangaById,
  createManga,
  updateManga,
  deleteManga,
  getFilteredManga,
  searchManga,
};
