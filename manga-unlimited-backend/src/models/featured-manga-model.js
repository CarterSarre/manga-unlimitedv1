const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");
const Manga = require("./manga-model");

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

FeaturedManga.belongsTo(Manga, { foreignKey: "manga_id" });

module.exports = FeaturedManga;
