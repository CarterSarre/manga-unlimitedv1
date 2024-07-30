const Sequelize = require("sequelize");
const FeaturedManga = require("../models/featuredManga");
const Manga = require("../models/manga");

const getAllFeaturedManga = async (req, res) => {
  try {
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
    res.status(500).json({ error: "Internal Server Error" });
  }
};

module.exports = {
  getAllFeaturedManga,
};
