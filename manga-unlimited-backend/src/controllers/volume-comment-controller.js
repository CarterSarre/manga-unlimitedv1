const VolumeComments = require("../models/volume-comment-model");
const User = require("../models/user-model");

/**
 * Get all comments for a volume
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns JSON Array of comments for a volume
 * @throws {Error} 500 - Internal Server Error
 */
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

/**
 * Post a comment on a volume
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns 201 - Successfully posted comment
 * @throws {Error} 500 - Internal Server Error
 */
const postVolumeComment = async (req, res) => {
  const { user_id, comment } = req.body;
  const { volume_id } = req.params;

  // Validate comment length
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

/**
 * Update a comment on a volume
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns 200 - Successfully updated comment
 * @throws {Error} 500 - Internal Server Error
 */
const updateVolumeComment = async (req, res) => {
  const { comment_id } = req.params;
  const { comment } = req.body;

  // Validate comment length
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

/**
 * Delete a comment on a volume
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns 200 - Successfully deleted comment
 * @throws {Error} 500 - Internal Server Error
 */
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

// Export all functions
module.exports = {
  getVolumeComments,
  postVolumeComment,
  updateVolumeComment,
  deleteVolumeComment,
};
