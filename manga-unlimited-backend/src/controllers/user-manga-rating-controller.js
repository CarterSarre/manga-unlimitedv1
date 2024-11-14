const Sequelize = require("sequelize");
const UserRatingManga = require("../models/user-manga-rating-model");

/**
 * Get a user's rating for a manga
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns JSON Object of user's rating for a manga
 * @throws {Error} 500 - Internal Server Error
 */
const getRating = async (req, res) => {
  const { mangaId, userId } = req.params;
  try {
    const rating = await UserRatingManga.findOne({
      where: { manga_id: mangaId, user_id: userId },
    });
    if (!rating) {
      res.status(200).json({ rating: 0 });
    } else {
      res.status(200).json(rating);
    }
  } catch (error) {
    res.status(500).json({ error: "Internal server error" });
  }
};

/**
 * Add or update a user's rating for a manga
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns 200 - Successfully added or updated rating
 * @throws {Error} 500 - Internal Server Error
 */
const addOrUpdateRating = async (req, res) => {
  const { mangaId, userId } = req.params;
  const { rating } = req.body;

  try {
    const [ratingInstance, created] = await UserRatingManga.upsert({
      user_id: userId,
      manga_id: mangaId,
      rating: rating,
    });

    res.json({
      message: created ? "Rating created" : "Rating updated",
      ratingInstance,
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

/**
 * Delete a user's rating for a manga
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns 200 - Successfully deleted rating
 * @throws {Error} 500 - Internal Server Error
 */
const deleteRating = async (req, res) => {
  const { mangaId, userId } = req.params;

  try {
    const result = await UserRatingManga.destroy({
      where: {
        user_id: userId,
        manga_id: mangaId,
      },
    });

    if (result) {
      res.status(200).json();
    } else {
      res.status(404).json({ error: "Rating not found." });
    }
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

// Export all functions
module.exports = {
  getRating,
  addOrUpdateRating,
  deleteRating,
};
