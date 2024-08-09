const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");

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

MangaCollection.associate = (models) => {
  MangaCollection.belongsTo(models.User, { foreignKey: "user_id" });
  MangaCollection.belongsTo(models.Manga, {
    foreignKey: "manga_id",
    as: "Manga",
  });
};

module.exports = MangaCollection;
