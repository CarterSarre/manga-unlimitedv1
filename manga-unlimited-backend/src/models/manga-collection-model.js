const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");
const Manga = require("./manga-model");
const User = require("./user-model");

const MangaCollection = sequelize.define(
  "MangaCollection",
  {
    user_id: {
      type: DataTypes.INTEGER,
      primaryKey: true,
      references: {
        model: "users",
        key: "user_id",
      },
    },
    manga_id: {
      type: DataTypes.INTEGER,
      primaryKey: true,
      references: {
        model: "manga",
        key: "manga_id",
      },
    },
  },
  {
    tableName: "manga_collection",
    timestamps: false,
  }
);

MangaCollection.belongsTo(User, { foreignKey: "user_id" });
MangaCollection.belongsTo(Manga, { foreignKey: "manga_id" });

module.exports = MangaCollection;
