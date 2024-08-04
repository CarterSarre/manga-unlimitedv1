const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");

const Users = sequelize.define(
  "Users",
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

Users.associate = (models) => {
  Users.hasMany(models.MangaCollection, { foreignKey: "user_id" });
  Users.hasMany(models.VolumeCollection, { foreignKey: "user_id" });
  Users.hasMany(models.UserRatingsManga, { foreignKey: "user_id" });
  Users.hasMany(models.UserRatingsVolume, { foreignKey: "user_id" });
  Users.hasMany(models.VolumeComments, { foreignKey: "user_id" });
  Users.hasMany(models.ForumPost, { foreignKey: "user_id" });
  Users.hasMany(models.ForumComment, { foreignKey: "user_id" });
};

module.exports = Users;
