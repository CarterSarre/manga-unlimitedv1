const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");
const Volume = require("./volume-model");
const User = require("./user-model");

const UserRatingVolume = sequelize.define(
  "UserRatingVolume",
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
    volume_id: {
      type: DataTypes.INTEGER,
      allowNull: false,
    },
    rating: {
      type: DataTypes.DECIMAL(2, 1),
      allowNull: false,
    },
  },
  {
    tableName: "user_ratings_volume",
    timestamps: false,
  }
);

UserRatingVolume.belongsTo(User, { foreignKey: "user_id" });
UserRatingVolume.belongsTo(Volume, { foreignKey: "volume_id" });

module.exports = UserRatingVolume;
