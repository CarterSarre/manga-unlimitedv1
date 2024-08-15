const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");
const Manga = require("./manga-model");
const User = require("./user-model");
const VolumeCollection = require("./volumecollection-model");
const VolumeComments = require("./volume-comment-model");

const Volume = sequelize.define(
  "Volume",
  {
    volume_id: {
      type: DataTypes.INTEGER,
      autoIncrement: true,
      primaryKey: true,
    },
    manga_id: {
      type: DataTypes.INTEGER,
      references: {
        model: "manga",
        key: "manga_id",
      },
    },
    title: {
      type: DataTypes.STRING(255),
      allowNull: false,
    },
    author: {
      type: DataTypes.STRING(255),
      allowNull: false,
    },
    genre: {
      type: DataTypes.STRING(255),
      allowNull: false,
    },
    synopsis: {
      type: DataTypes.TEXT,
    },
    publish_Date: {
      type: DataTypes.DATE,
    },
    status: {
      type: DataTypes.STRING(50),
      defaultValue: null,
    },
    cover_image: {
      type: DataTypes.STRING(255),
      allowNull: false,
    },
    rating: {
      type: DataTypes.DECIMAL(2, 1),
    },
  },
  {
    tableName: "volume",
    timestamps: false,
  }
);

Volume.associate = () => {
  Volume.belongsTo(Manga, { foreignKey: "manga_id" });
  Volume.hasMany(VolumeCollection, { foreignKey: "volume_id" });
  Volume.hasMany(VolumeComments, { foreignKey: "volume_id" });
};

module.exports = Volume;
