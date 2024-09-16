const Sequelize = require("sequelize");
const Forum = require("../models/forum-model");
const User = require("../models/user-model");

const getAllForumPosts = async (req, res) => {
  try {
    const page = parseInt(req.query.page) || 1;
    const limit = parseInt(req.query.limit) || 10;
    const offset = (page - 1) * limit;

    const totalPosts = await Forum.count();

    const posts = await Forum.findAll({
      include: [{ model: User, attributes: ["username", "isAdmin"] }],
      limit: limit,
      offset: offset,
      order: [["date_posted", "DESC"]],
    });

    res.status(200).json({
      posts,
      totalPages: Math.ceil(totalPosts / limit),
    });
  } catch (error) {
    console.error("Error fetching forum posts:", error);
    res
      .status(500)
      .json({ error: "An error has occurred while fetching all forum posts." });
  }
};

const getForumPostById = async (req, res) => {
  const { id } = req.params;

  try {
    const post = await Forum.findByPk(id, {
      include: {
        model: User,
        attributes: ["username"],
      },
    });

    if (post) {
      res.status(200).json(post);
    } else {
      res.status(400).json({ message: "Forum post not found" });
    }
  } catch (error) {
    console.error("Error fetching forum post by ID: ", error);
    res
      .status(500)
      .json({ error: "An error has occurred when fetching forum post by id." });
  }
};

const createForumPost = async (req, res) => {
  try {
    const { user_id, title, description } = req.body;

    if (!user_id || !title || !description) {
      return res
        .status(400)
        .json({ error: "Please provide all required fields." });
    }

    const post = await Forum.create({
      user_id,
      title,
      description,
    });

    res.status(201).json({ message: "Forum post created successfully", post });
  } catch (error) {
    console.error("Error creating forum post: ", error);
    res
      .status(500)
      .json({ error: "An error has occurred while creating the forum post." });
  }
};

const updateForumPost = async (req, res) => {
  const { id } = req.params;
  const { title, description } = req.body;

  try {
    const post = await Forum.findByPk(id);

    if (post) {
      post.title = title || post.title;
      post.description = description || post.description;

      await post.save();
      res.status(200).json(post);
    } else {
      res.status(404).json({ message: "Forum post not found" });
    }
  } catch (error) {
    console.error("Error updating forum post: ", error);
    res
      .status(500)
      .json({ error: "An error has occurred while updating the forum post." });
  }
};

const deleteForumPost = async (req, res) => {
  const { id } = req.params;

  try {
    const result = await Forum.destroy({
      where: { post_id: id },
    });

    if (result > 0) {
      res.status(200).json({ message: "Forum post deleted successfully" });
    } else {
      res.status(404).json({ message: "Forum post not found" });
    }
  } catch (error) {
    console.error("Error deleting forum post: ", error);
    res
      .status(500)
      .json({ error: "An error has occured while deleting the forum post." });
  }
};

module.exports = {
  getAllForumPosts,
  getForumPostById,
  createForumPost,
  updateForumPost,
  deleteForumPost,
};
