const express = require("express");
const router = express.Router();
const forumCommentController = require("../controllers/forum-comment-controller");

// Routes for forum comments
router.get("/post/:post_id/comments", forumCommentController.getPostComments);
router.post("/post/:post_id/comments", forumCommentController.postPostComment);
router.put(
  "/post/:post_id/comment/:comment_id",
  forumCommentController.updatePostComment
);
router.delete(
  "/post/:post_id/comment/:comment_id",
  forumCommentController.deletePostComment
);

module.exports = router;
