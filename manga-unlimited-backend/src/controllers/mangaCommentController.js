const MangaComments = require("../models/MangaComments");
const User = require("../models/User");

const getMangaComments = async (req, res) => {
  const { manga_id } = req.params;

  try {
    const comments = await MangaComments.findAll({
      where: { manga_id: manga_id },
      include: [{ model: User, attributes: ["username", "isAdmin"] }],
      order: [["date_posted", "DESC"]],
    });

    res.status(200).json(comments);
  } catch (error) {
    console.error("Error fetching manga comments:", error);
    res.status(500).json({ error: "Failed to fetch manga comments" });
  }
};

const postMangaComment = async (req, res) => {
  try {
    const { user_id, comment } = req.body;
    const newComment = await MangaComments.create({
      manga_id: req.params.manga_id,
      user_id,
      comment,
    });
    res.status(201).json(newComment);
  } catch (error) {
    res.status(500).json({ error: "Failed to post comment" });
  }
};

const updateMangaComment = async (req, res) => {
  const { comment_id } = req.params;
  const { comment } = req.body;

  try {
    const [updated] = await MangaComments.update(
      { comment },
      {
        where: { id: comment_id },
        returning: true,
      }
    );

    if (updated) {
      const updatedComment = await MangaComments.findByPk(comment_id);
      res.status(200).json(updatedComment);
    } else {
      res.status(404).json({ error: "Comment not found" });
    }
  } catch (error) {
    res.status(500).json({ error: "Failed to update comment" });
  }
};

const deleteMangaComment = async (req, res) => {
  const { comment_id } = req.params;

  try {
    const deleted = await MangaComments.destroy({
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
  getMangaComments,
  postMangaComment,
  updateMangaComment,
  deleteMangaComment,
};
