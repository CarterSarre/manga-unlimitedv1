const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");

const VolumeComment = sequelize.define(
  "VolumeComment",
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
        model: "volume",
        key: "volume_id",
      },
    },
    user_id: {
      type: DataTypes.INTEGER,
      allowNull: false,
      references: {
        model: "users",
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

module.exports = VolumeComment;
