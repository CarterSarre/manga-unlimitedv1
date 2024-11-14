const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");
const Manga = require("./manga-model");
const User = require("./user-model");

// Define the volume collection model with its attributes: user_id, volume_id, manga_id, and status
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

// Associate the volume collection with the user, manga, and volume tables
VolumeCollection.belongsTo(User, { foreignKey: "user_id" });
VolumeCollection.belongsTo(Manga, { foreignKey: "manga_id" });

// Export the volume collection model
module.exports = VolumeCollection;
