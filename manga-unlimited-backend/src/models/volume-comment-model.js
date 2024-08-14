const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");
const Volume = require("./volume-model");
const User = require("./user-model");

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

VolumeComments.belongsTo(User, { foreignKey: "user_id" });

module.exports = VolumeComments;
