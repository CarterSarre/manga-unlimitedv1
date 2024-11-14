const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");
const Manga = require("./manga-model");

// Define the featured manga model with its attributes: id, manga_id, and order
const FeaturedManga = sequelize.define(
  "FeaturedManga",
  {
    id: {
      type: DataTypes.INTEGER,
      autoIncrement: true,
      primaryKey: true,
    },
    manga_id: {
      type: DataTypes.INTEGER,
      allowNull: false,
    },
    order: {
      type: DataTypes.INTEGER,
      allowNull: false,
    },
  },
  {
    tableName: "featured_manga",
    timestamps: false,
  }
);

// Associate the featured manga with the manga table
FeaturedManga.belongsTo(Manga, { foreignKey: "manga_id" });

// Export the featured manga model
module.exports = FeaturedManga;
