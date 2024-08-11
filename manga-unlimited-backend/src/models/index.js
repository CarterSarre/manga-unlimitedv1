const Sequelize = require("sequelize");
const sequelize = require("../config/database");

const User = require("./user");
const MangaComments = require("./mangaComments");

const db = {
  User: User(sequelize, Sequelize.DataTypes),
  MangaComments: MangaComments(sequelize, Sequelize.DataTypes),
};

// Define associations here
db.User.hasMany(db.MangaComments, { foreignKey: "user_id" });
db.MangaComments.belongsTo(db.User, { foreignKey: "user_id" });

module.exports = db;
