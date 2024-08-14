const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");
const Manga = require("./manga-model");
const User = require("./user-model");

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

MangaComments.belongsTo(User, { foreignKey: "user_id" });
MangaComments.belongsTo(Manga, { foreignKey: "manga_id" });

module.exports = MangaComments;
