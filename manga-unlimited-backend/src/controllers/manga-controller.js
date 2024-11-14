const Sequelize = require("sequelize");
const Manga = require("../models/manga-model");
const Volume = require("../models/volume-model");
const { validateCoverImageUrl } = require("../utils/validator");

/**
 * Get all manga
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns JSON Array of manga
 * @throws {Error} 500 - Internal Server Error
 */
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

/**
 * Get a manga by ID
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns JSON Manga
 * @throws {Error} 500 - Internal Server Error
 */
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

/**
 * Create a new manga
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns 201 - Successfully created manga
 * @throws {Error} 500 - Internal Server Error
 */
const createManga = async (req, res) => {
  try {
    const { title, author, genre, synopsis, publishDate, coverImage } =
      req.body;

    // Check if all required fields are present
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

    // Check if a manga with the same title already exists
    const existingManga = await Manga.findOne({ where: { title } });
    if (existingManga) {
      return res
        .status(400)
        .json({ error: "A manga with this title already exists." });
    }

    // Check if the cover image URL is valid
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

/**
 * Update a manga
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns 200 - Successfully updated manga
 * @throws {Error} 500 - Internal Server Error
 */
const updateManga = async (req, res) => {
  const { id } = req.params;
  const { title, author, genre, synopsis, publish_Date, cover_image } =
    req.body;

  // Check if a manga with the same title already exists
  const existingManga = await Manga.findOne({ where: { title } });
  if (existingManga && existingManga.manga_id != id) {
    return res
      .status(400)
      .json({ error: "A manga with this title already exists." });
  }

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
      res.status(200).json({ message: "Manga updated successfully!", manga });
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

/**
 * Delete a manga
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns 200 - Successfully deleted manga
 * @throws {Error} 500 - Internal Server Error
 */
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

/**
 * Get a filtered list of manga
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns JSON Array of filtered manga
 * @throws {Error} 500 - Internal Server Error
 */
const getFilteredManga = async (req, res) => {
  const { genre, title, sortBy, page = 1, limit = 8 } = req.query;

  try {
    // Create filters object
    const filters = {};
    if (genre) filters.genre = { [Sequelize.Op.like]: `%${genre}%` }; // Filter by genre
    if (title) filters.title = { [Sequelize.Op.like]: `${title}%` }; // Filter by title

    let sortOptions;
    // Set sort options based on sortBy parameter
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

    const offset = (page - 1) * limit; // Calculate offset

    // Find and count all manga that match the filters
    const { count, rows } = await Manga.findAndCountAll({
      where: filters,
      order: sortOptions,
      limit: parseInt(limit, 10),
      offset: parseInt(offset, 10),
    });

    const totalPages = Math.ceil(count / limit); // Calculate total number of pages

    // Return filtered manga and total number of pages
    res.status(200).json({
      manga: rows,
      totalPages,
    });
  } catch (error) {
    console.error("Error fetching manga:", error);
    res.status(500).json({
      error: "An error has occurred when fetching manga using filters.",
    });
  }
};

/**
 * Search for manga by title
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns JSON Array of search results
 * @throws {Error} 500 - Internal Server Error
 */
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

// Export all functions
module.exports = {
  getAllManga,
  getMangaById,
  createManga,
  updateManga,
  deleteManga,
  getFilteredManga,
  searchManga,
};
