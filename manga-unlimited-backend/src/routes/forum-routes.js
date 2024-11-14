const express = require("express");
const router = express.Router();
const forumController = require("../controllers/forum-controller");

// Routes for forum
router.get("/forum-post", forumController.getAllForumPosts);
router.get("/forum-post/:id", forumController.getForumPostById);
router.post("/forum-post", forumController.createForumPost);
router.put("/forum-post/:id", forumController.updateForumPost);
router.delete("/forum-post/:id", forumController.deleteForumPost);

module.exports = router;
