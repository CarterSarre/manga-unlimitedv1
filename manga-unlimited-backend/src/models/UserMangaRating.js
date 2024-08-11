const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");
const Manga = require("./Manga");
const User = require("./User");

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

UserRatingManga.belongsTo(User, { foreignKey: "user_id" });
UserRatingManga.belongsTo(Manga, { foreignKey: "manga_id" });

module.exports = UserRatingManga;
