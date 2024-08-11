const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");

const User = sequelize.define(
  "User",
  {
    user_id: {
      type: DataTypes.INTEGER,
      autoIncrement: true,
      primaryKey: true,
    },
    username: {
      type: DataTypes.STRING(255),
      allowNull: false,
    },
    email: {
      type: DataTypes.STRING(255),
      allowNull: false,
    },
    password: {
      type: DataTypes.STRING(255),
      allowNull: false,
    },
    isAdmin: {
      type: DataTypes.BOOLEAN,
      defaultValue: false,
    },
    reset_password_token: {
      type: DataTypes.STRING,
      allowNull: true,
    },
    reset_password_expires: {
      type: DataTypes.DATE,
      allowNull: true,
    },
  },
  {
    tableName: "users",
    timestamps: false,
  }
);

User.associate = (models) => {
  User.hasMany(models.MangaCollection, { foreignKey: "user_id" });
  User.hasMany(models.VolumeCollection, { foreignKey: "user_id" });
  User.hasMany(models.UserRatingsManga, { foreignKey: "user_id" });
  User.hasMany(models.UserRatingsVolume, { foreignKey: "user_id" });
  User.hasMany(models.MangaComments, { foreignKey: "user_id" });
  User.hasMany(models.VolumeComments, { foreignKey: "user_id" });
  User.hasMany(models.ForumPost, { foreignKey: "user_id" });
  User.hasMany(models.ForumComment, { foreignKey: "user_id" });
};

module.exports = User;
