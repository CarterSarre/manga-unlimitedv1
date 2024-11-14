const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");
const Manga = require("./manga-model");
const User = require("./user-model");

// Define the manga collection model with its attributes: user_id and manga_id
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

// Associate the manga collection with the user and manga tables
MangaCollection.belongsTo(User, { foreignKey: "user_id" });
MangaCollection.belongsTo(Manga, { foreignKey: "manga_id" });

// Export the manga collection model
module.exports = MangaCollection;
