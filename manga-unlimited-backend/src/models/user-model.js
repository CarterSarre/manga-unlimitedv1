const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");

// Define the user model with its attributes: user_id, username, email, password, isAdmin, reset_password_token, and reset_password_expires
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

// Associate the user with the manga collection, volume collection, user ratings manga, user ratings volume, manga comments, volume comments, forum posts, and forum comments tables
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

// Export the user model
module.exports = User;
