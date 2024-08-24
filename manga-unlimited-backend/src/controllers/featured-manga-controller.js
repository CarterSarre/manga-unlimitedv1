const FeaturedManga = require("../models/featured-manga-model");
const Manga = require("../models/manga-model");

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
    res.status(500).json({ error: "Internal Server Error" });
  }
};

module.exports = {
  getAllFeaturedManga,
  updateFeaturedManga,
};
