const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");
const Manga = require("./manga-model");
const User = require("./user-model");
const Volume = require("./volume-model");

const VolumeCollection = sequelize.define(
  "VolumeCollection",
  {
    user_id: {
      type: DataTypes.INTEGER,
      primaryKey: true,
      references: {
        model: "users",
        key: "user_id",
      },
    },
    volume_id: {
      type: DataTypes.INTEGER,
      primaryKey: true,
      references: {
        model: "volume",
        key: "volume_id",
      },
    },
    manga_id: {
      type: DataTypes.INTEGER,
      references: {
        model: "manga",
        key: "manga_id",
      },
    },
    status: {
      type: DataTypes.ENUM("reading", "read", "plan to read"),
      allowNull: false,
      defaultValue: "plan to read",
    },
  },
  {
    tableName: "volume_collection",
    timestamps: false,
  }
);

VolumeCollection.belongsTo(User, { foreignKey: "user_id" });
VolumeCollection.belongsTo(Manga, { foreignKey: "manga_id" });

module.exports = VolumeCollection;
