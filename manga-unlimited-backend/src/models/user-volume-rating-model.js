const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");
const Volume = require("./volume-model");
const User = require("./user-model");

// Define the user volume rating model with its attributes: rating_id, user_id, volume_id, and rating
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

// Associate the user volume rating with the user and volume tables
UserRatingVolume.belongsTo(User, { foreignKey: "user_id" });
UserRatingVolume.belongsTo(Volume, { foreignKey: "volume_id" });

// Export the user volume rating model
module.exports = UserRatingVolume;
