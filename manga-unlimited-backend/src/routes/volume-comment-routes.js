const express = require("express");
const router = express.Router();
const volumeCommentController = require("../controllers/volume-comment-controller");

// Routes for volume comments
router.get(
  "/volume/:volume_id/comments",
  volumeCommentController.getVolumeComments
);
router.post(
  "/volume/:volume_id/comments",
  volumeCommentController.postVolumeComment
);
router.put(
  "/volume/:volume_id/comment/:comment_id",
  volumeCommentController.updateVolumeComment
);
router.delete(
  "/volume/:volume_id/comment/:comment_id",
  volumeCommentController.deleteVolumeComment
);

module.exports = router;
