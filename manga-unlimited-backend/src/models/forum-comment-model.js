const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");
const Forum = require("./forum-model");
const User = require("./user-model");

const ForumComment = sequelize.define(
  "ForumComment",
  {
    comment_id: {
      type: DataTypes.INTEGER,
      autoIncrement: true,
      primaryKey: true,
    },
    post_id: {
      type: DataTypes.INTEGER,
      allowNull: false,
      references: {
        model: "Forum",
        key: "post_id",
      },
    },
    user_id: {
      type: DataTypes.INTEGER,
      allowNull: false,
      references: {
        model: "User",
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
    tableName: "forum_comment",
    timestamps: false,
  }
);

ForumComment.belongsTo(User, { foreignKey: "user_id" });
ForumComment.belongsTo(Forum, { foreignKey: "post_id" });

module.exports = ForumComment;
