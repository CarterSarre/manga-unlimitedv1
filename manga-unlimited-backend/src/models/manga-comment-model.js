const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");
const Manga = require("./manga-model");
const User = require("./user-model");

// Define the manga comment model with its attributes: comment_id, manga_id, user_id, comment, and date_posted
const MangaComments = sequelize.define(
  "MangaComments",
  {
    comment_id: {
      type: DataTypes.INTEGER,
      autoIncrement: true,
      primaryKey: true,
    },
    manga_id: {
      type: DataTypes.INTEGER,
      allowNull: false,
      references: {
        model: "Manga",
        key: "manga_id",
      },
    },
    user_id: {
      type: DataTypes.INTEGER,
      allowNull: false,
      references: {
        model: "User",
        key: "user_id",
      },
    },
    comment: {
      type: DataTypes.TEXT,
      allowNull: false,
    },
    date_posted: {
      type: DataTypes.DATE,
      defaultValue: DataTypes.NOW,
    },
  },
  {
    tableName: "manga_comments",
    timestamps: false,
  }
);

// Associate the manga comment with the user and manga tables
MangaComments.belongsTo(User, { foreignKey: "user_id" });
MangaComments.belongsTo(Manga, { foreignKey: "manga_id" });

// Export the manga comment model
module.exports = MangaComments;
