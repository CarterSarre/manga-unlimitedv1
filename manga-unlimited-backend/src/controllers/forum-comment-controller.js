const ForumComment = require("../models/forum-comment-model");
const User = require("../models/user-model");

const getPostComments = async (req, res) => {
  const { post_id } = req.params;

  try {
    const comments = await ForumComment.findAll({
      where: { post_id },
      include: [{ model: User, attributes: ["username", "isAdmin"] }],
      order: [["date_posted", "DESC"]],
    });

    res.status(200).json(comments);
  } catch (error) {
    console.error("Error fetching forum post comments:", error);
    res.status(500).json({
      error: "An error has occurred while fetching forum post comments.",
    });
  }
};

const postPostComment = async (req, res) => {
  const { user_id, comment } = req.body;
  const { post_id } = req.params;

  if (comment.length > 255) {
    return res.status(400).json({ error: "Comment exceeds 255 characters" });
  }

  try {
    const newComment = await ForumComment.create({
      post_id,
      user_id,
      comment,
    });

    res.status(201).json(newComment);
  } catch (error) {
    console.error("Error when posting forum comment :", error);
    res
      .status(500)
      .json({ error: "An error has occurred while posting forum comment." });
  }
};

const updatePostComment = async (req, res) => {
  const { comment_id } = req.params;
  const { comment } = req.body;

  if (comment.length > 255) {
    return res.status(400).json({ error: "Comment exceeds 255 characters" });
  }

  try {
    const [updated] = await ForumComment.update(
      { comment },
      { where: { comment_id } }
    );

    if (updated) {
      const updatedComment = await ForumComment.findByPk(comment_id);
      res.status(200).json(updatedComment);
    } else {
      res.status(404).json({ error: "Comment not found" });
    }
  } catch (error) {
    console.error("Error when updating forum comment :", error);
    res.status(500).json({
      error: "An error has occurred while updating forum post comment.",
    });
  }
};

const deletePostComment = async (req, res) => {
  const { comment_id } = req.params;

  try {
    const deleted = await ForumComment.destroy({
      where: { comment_id },
    });

    if (deleted) {
      res.status(200).json({ message: "Comment deleted successfully" });
    } else {
      res.status(404).json({ error: "Comment not found" });
    }
  } catch (error) {
    console.error("Error when deleting forum comment :", error);
    res
      .status(500)
      .json({
        error: "An error has occurred while deleting forum post comment.",
      });
  }
};

module.exports = {
  getPostComments,
  postPostComment,
  updatePostComment,
  deletePostComment,
};
