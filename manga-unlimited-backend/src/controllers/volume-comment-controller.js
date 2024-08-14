const VolumeComments = require("../models/volume-comment-model");
const User = require("../models/user-model");

const getVolumeComments = async (req, res) => {
  const { volume_id } = req.params;

  try {
    const comments = await VolumeComments.findAll({
      where: { volume_id },
      include: [{ model: User, attributes: ["username", "isAdmin"] }],
      order: [["date_posted", "DESC"]],
    });

    res.status(200).json(comments);
  } catch (error) {
    console.error("Error fetching manga comments:", error);
    res.status(500).json({ error: "Failed to fetch manga comments" });
  }
};

const postVolumeComment = async (req, res) => {
  const { user_id, comment } = req.body;
  const { volume_id } = req.params;

  if (comment.length > 255) {
    return res.status(400).json({ error: "Comment exceeds 255 characters" });
  }

  try {
    const newComment = await VolumeComments.create({
      volume_id,
      user_id,
      comment,
    });

    res.status(201).json(newComment);
  } catch (error) {
    res.status(500).json({ error: "Failed to post comment" });
  }
};

const updateVolumeComment = async (req, res) => {
  const { comment_id } = req.params;
  const { comment } = req.body;

  if (comment.length > 255) {
    return res.status(400).json({ error: "Comment exceeds 255 characters" });
  }

  try {
    const [updated] = await VolumeComments.update(
      { comment },
      { where: { comment_id } }
    );

    if (updated) {
      const updatedComment = await VolumeComments.findByPk(comment_id);
      res.status(200).json(updatedComment);
    } else {
      res.status(404).json({ error: "Comment not found" });
    }
  } catch (error) {
    res.status(500).json({ error: "Failed to update comment" });
  }
};

const deleteVolumeComment = async (req, res) => {
  const { comment_id } = req.params;

  try {
    const deleted = await VolumeComments.destroy({
      where: { comment_id },
    });

    if (deleted) {
      res.status(200).json({ message: "Comment deleted successfully" });
    } else {
      res.status(404).json({ error: "Comment not found" });
    }
  } catch (error) {
    res.status(500).json({ error: "Failed to delete comment" });
  }
};

module.exports = {
  getVolumeComments,
  postVolumeComment,
  updateVolumeComment,
  deleteVolumeComment,
};
