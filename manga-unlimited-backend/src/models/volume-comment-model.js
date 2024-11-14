const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");
const User = require("./user-model");

// Define the volume comment model with its attributes: comment_id, volume_id, user_id, comment, and date_posted
const VolumeComments = sequelize.define(
  "VolumeComments",
  {
    comment_id: {
      type: DataTypes.INTEGER,
      autoIncrement: true,
      primaryKey: true,
    },
    volume_id: {
      type: DataTypes.INTEGER,
      allowNull: false,
      references: {
        model: "Volume",
        key: "volume_id",
      },
    },
    user_id: {
      type: DataTypes.INTEGER,
      allowNull: false,
      references: {
        model: "Users",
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
    tableName: "volume_comments",
    timestamps: false,
  }
);

// Associate the volume comment with the user and volume tables
VolumeComments.belongsTo(User, { foreignKey: "user_id" });

// Export the volume comment model
module.exports = VolumeComments;
