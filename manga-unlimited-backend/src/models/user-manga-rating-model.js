const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");
const Manga = require("./manga-model");
const User = require("./user-model");

// Define the user manga rating model with its attributes: rating_id, user_id, manga_id, and rating
const UserRatingManga = sequelize.define(
  "UserRatingManga",
  {
    rating_id: {
      type: DataTypes.INTEGER,
      autoIncrement: true,
      primaryKey: true,
      allowNull: false,
    },
    user_id: {
      type: DataTypes.INTEGER,
      allowNull: false,
    },
    manga_id: {
      type: DataTypes.INTEGER,
      allowNull: false,
    },
    rating: {
      type: DataTypes.DECIMAL(2, 1),
      allowNull: false,
    },
  },
  {
    tableName: "user_ratings_manga",
    timestamps: false,
  }
);

// Associate the user manga rating with the user and manga tables
UserRatingManga.belongsTo(User, { foreignKey: "user_id" });
UserRatingManga.belongsTo(Manga, { foreignKey: "manga_id" });

// Export the user manga rating model
module.exports = UserRatingManga;
