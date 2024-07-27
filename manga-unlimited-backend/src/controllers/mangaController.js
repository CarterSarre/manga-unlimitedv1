const Sequelize = require("sequelize");
const Manga = require("../models/manga");

const getAllManga = async (req, res) => {
  try {
    const manga = await Manga.findAll();
    res.status(200).json(manga);
  } catch (error) {
    console.error("Error fetching manga:", error);
    res.status(500).json({ error: "Internal Server Error" });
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
    res.status(500).json({ error: "Interal Server Error" });
  }
};

const getMangaByTitle = async (req, res) => {
  const { title } = req.params;

  try {
    const manga = await Manga.findOne({ where: { title: title } });

    if (manga) {
      res.status(200).json(manga);
    } else {
      res.status(404).json({ message: "Manga not found" });
    }
  } catch (error) {
    console.error("Error fetching manga by Title: ", error);
    res.status(500).json({ error: "Interal Server Error" });
  }
};

const createManga = async (req, res) => {
  try {
    const {
      title,
      author,
      genre,
      synopsis,
      publish_Date,
      cover_image,
      rating,
    } = req.body;

    if (!title || !author || !genre || !cover_image) {
      return res
        .status(400)
        .json({ error: "Please provide all required fields." });
    }

    const newManga = await Manga.create({
      title,
      author,
      genre,
      synopsis,
      publish_Date,
      cover_image,
      rating,
    });

    res.status(201).json(newManga);
  } catch (error) {
    console.error("Error creating manga: ", error);
    res.status(500).json({ error: "Failed to create manga" });
  }
};

const updateManga = async (req, res) => {
  const { id } = req.params;
  const { title, author, genre, synopsis, publish_Date, cover_image, rating } =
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
      manga.rating = rating || manga.rating;

      await manga.save();
      res.status(200).json(manga);
    } else {
      res.status(404).json({ message: "Manga not found" });
    }
  } catch (error) {
    console.error("Error updating manga:", error);
    res.status(500).json({ error: "Failed to update manga" });
  }
};

const deleteManga = async (req, res) => {
  const { id } = req.params;

  try {
    const result = await Manga.destroy({
      where: { manga_id: id },
    });

    if (result > 0) {
      res.status(200).json({ message: "Manga deleted successfully" });
    } else {
      res.status(404).json({ message: "Manga not found" });
    }
  } catch (error) {
    console.error("Error deleting manga: ", error);
    res.status(500).json({ error: "Failed to delete manga" });
  }
};

const getFilteredManga = async (req, res) => {
  const { genre, title, sortBy, sortOrder } = req.query;

  try {
    const filters = {};
    if (genre) filters.genre = { [Sequelize.Op.like]: `%${genre}%` };
    if (title) filters.title = { [Sequelize.Op.like]: `${title}%` };

    console.log("Filters:", filters);
    const sortOptions = [];
    if (sortBy) {
      const order =
        sortOrder && ["ASC", "DESC"].includes(sortOrder.toUpperCase())
          ? sortOrder.toUpperCase()
          : "ASC";
      sortOptions.push([sortBy, order]);
    }

    const manga = await Manga.findAll({
      where: filters,
      order: sortOptions.length ? sortOptions : undefined,
    });

    res.status(200).json(manga);
  } catch (error) {
    console.error("Error fetching manga:", error);
    res.status(500).json({ error: "Failed to fetch manga" });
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
    console.error(error);
    res.status(500).send("Server Error");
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
  getMangaByTitle,
};
