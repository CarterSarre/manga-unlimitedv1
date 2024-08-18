const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");
const User = require("./user-model");

const Forum = sequelize.define(
  "Forum",
  {
    post_id: {
      type: DataTypes.INTEGER,
      autoIncrement: true,
      primaryKey: true,
    },
    user_id: {
      type: DataTypes.INTEGER,
      allowNull: false,
      references: {
        model: "users",
        key: "user_id",
      },
      onDelete: "CASCADE",
    },
    title: {
      type: DataTypes.STRING(50),
      allowNull: false,
    },
    description: {
      type: DataTypes.TEXT,
      allowNull: false,
    },
    date_posted: {
      type: DataTypes.DATE,
      defaultValue: DataTypes.NOW,
    },
  },
  {
    tableName: "forum_post",
    timestamps: false,
  }
);

Forum.belongsTo(User, { foreignKey: "user_id" });

module.exports = Forum;
