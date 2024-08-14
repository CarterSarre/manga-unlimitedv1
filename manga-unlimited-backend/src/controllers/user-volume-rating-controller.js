const Sequelize = require("sequelize");
const UserRatingVolume = require("../models/user-volume-rating-model");

const getRating = async (req, res) => {
  const { volumeId, userId } = req.params;
  try {
    const rating = await UserRatingVolume.findOne({
      where: { volume_id: volumeId, user_id: userId },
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

const addOrUpdateRating = async (req, res) => {
  const { volumeId, userId } = req.params;
  const { rating } = req.body;

  try {
    const [ratingInstance, created] = await UserRatingVolume.upsert({
      user_id: userId,
      volume_id: volumeId,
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

const deleteRating = async (req, res) => {
  const { volumeId, userId } = req.params;

  try {
    const result = await UserRatingVolume.destroy({
      where: {
        user_id: userId,
        volume_id: volumeId,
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

module.exports = {
  getRating,
  addOrUpdateRating,
  deleteRating,
};
