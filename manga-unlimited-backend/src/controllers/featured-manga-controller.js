const FeaturedManga = require("../models/featured-manga-model");
const Manga = require("../models/manga-model");

/**
 * Get all featured manga
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns JSON Array of featured manga
 * @throws {Error} 500 - Internal Server Error
 */
const getAllFeaturedManga = async (req, res) => {
  try {
    // Get all featured manga from the database and include the id, title, and cover image of the manga
    const featuredManga = await FeaturedManga.findAll({
      include: {
        model: Manga,
        attributes: ["manga_id", "title", "cover_image"],
      },
      order: [["order", "ASC"]],
    });
    res.status(200).json(featuredManga);
  } catch (error) {
    console.error("Error fetching manga:", error);
    res
      .status(500)
      .json({ error: "An Error has occurred while fetching manga." });
  }
};

/**
 * Update featured manga
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns 200 - Successfully updated featured manga
 * @throws {Error} 500 - Internal Server Error
 */
const updateFeaturedManga = async (req, res) => {
  try {
    const { featuredManga } = req.body;

    for (let i = 0; i < featuredManga.length; i++) {
      await FeaturedManga.update(
        { manga_id: featuredManga[i] },
        { where: { order: i + 1 } }
      );
    }

    res.status(200).json({ message: "Featured manga updated successfully" });
  } catch (error) {
    console.error("Error updating featured manga:", error);
    res.status(500).json({
      error: "An Error has occurred while updating the featured manga.",
    });
  }
};

// Export all functions
module.exports = {
  getAllFeaturedManga,
  updateFeaturedManga,
};
