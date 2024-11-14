const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");

// Define the manga model with its attributes: manga_id, title, author, genre, synopsis, publish_Date, cover_image, and rating
const Manga = sequelize.define(
  "Manga",
  {
    manga_id: {
      type: DataTypes.INTEGER,
      autoIncrement: true,
      primaryKey: true,
      allowNull: false,
    },
    title: {
      type: DataTypes.STRING(255),
      allowNull: false,
    },
    author: {
      type: DataTypes.STRING(255),
      allowNull: false,
    },
    genre: {
      type: DataTypes.STRING(255),
      allowNull: false,
    },
    synopsis: {
      type: DataTypes.TEXT,
      allowNull: true,
    },
    publish_Date: {
      type: DataTypes.DATE,
      allowNull: true,
    },
    cover_image: {
      type: DataTypes.STRING(255),
      allowNull: false,
    },
    rating: {
      type: DataTypes.DECIMAL(2, 1),
      allowNull: true,
    },
  },
  {
    tableName: "manga",
    timestamps: false,
  }
);

// Associate the manga with the volume, manga collection, volume collection, user ratings manga, featured manga, manga comments, and user ratings manga tables
Manga.associate = (models) => {
  Manga.hasMany(models.Volume, { foreignKey: "manga_id" });
  Manga.hasMany(models.MangaCollection, {
    foreignKey: "manga_id",
  });
  Manga.hasMany(models.VolumeCollection, { foreignKey: "user_id" });
  Manga.hasMany(models.UserRatingsManga, { foreignKey: "manga_id" });
  Manga.hasMany(models.FeaturedManga, { foreignKey: "manga_id" });
  Manga.hasMany(models.MangaComments, { foreignKey: "manga_id" });
  Manga.hasMany(models.UserRatingsManga, { foreignKey: "manga_id" });
};

// Export the manga model
module.exports = Manga;
