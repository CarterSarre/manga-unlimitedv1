const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");
const Forum = require("./forum-model");
const User = require("./user-model");

// Define the forum comment model with its attributes: comment_id, post_id, user_id, comment, and date_posted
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

// Associate the forum comment with the user and forum tables
ForumComment.belongsTo(User, { foreignKey: "user_id" });
ForumComment.belongsTo(Forum, { foreignKey: "post_id" });

// Export the forum comment model
module.exports = ForumComment;
