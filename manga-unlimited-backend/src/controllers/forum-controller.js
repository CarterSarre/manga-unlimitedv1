const Sequelize = require("sequelize");
const Forum = require("../models/forum-model");
const User = require("../models/user-model");

/**
 * Get all forum posts
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns JSON Array of forum posts
 * @throws {Error} 500 - Internal Server Error
 */
const getAllForumPosts = async (req, res) => {
  try {
    const page = parseInt(req.query.page) || 1; // Default to first page
    const limit = parseInt(req.query.limit) || 10; // Default to 10 posts per page
    const offset = (page - 1) * limit; // Calculate offset

    const totalPosts = await Forum.count(); // Get total number of posts

    // Get all posts from the database
    const posts = await Forum.findAll({
      include: [{ model: User, attributes: ["username", "isAdmin"] }],
      limit: limit,
      offset: offset,
      order: [["date_posted", "DESC"]],
    });

    // return all posts and the total number of pages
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

/**
 * Get a forum post by ID
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns JSON Forum post
 * @throws {Error} 500 - Internal Server Error
 */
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

/**
 * Create a new forum post
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns 201 - Successfully created forum post
 * @throws {Error} 500 - Internal Server Error
 */
const createForumPost = async (req, res) => {
  try {
    const { user_id, title, description } = req.body;

    // Check if all required fields are present
    if (!user_id || !title || !description) {
      return res
        .status(400)
        .json({ error: "Please provide all required fields." });
    }

    if (title.length > 50) {
      return res
        .status(400)
        .json({ error: "Title must be less than 50 characters." });
    }

    if (description.length > 500) {
      return res
        .status(400)
        .json({ error: "Description must be less than 500 characters." });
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

/**
 * Update a forum post
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns 200 - Successfully updated forum post
 * @throws {Error} 500 - Internal Server Error
 */
const updateForumPost = async (req, res) => {
  const { id } = req.params;
  const { user_id, title, description } = req.body;

  if (!user_id || !title || !description) {
    return res
      .status(400)
      .json({ error: "Please provide all required fields." });
  }

  if (title.length > 50) {
    return res
      .status(400)
      .json({ error: "Title must be less than 50 characters." });
  }

  if (description.length > 500) {
    return res
      .status(400)
      .json({ error: "Description must be less than 500 characters." });
  }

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

/**
 * Delete a forum post
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns 200 - Successfully deleted forum post
 * @throws {Error} 500 - Internal Server Error
 */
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

// Export all functions
module.exports = {
  getAllForumPosts,
  getForumPostById,
  createForumPost,
  updateForumPost,
  deleteForumPost,
};
