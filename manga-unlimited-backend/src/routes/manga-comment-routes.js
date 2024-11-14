const express = require("express");
const router = express.Router();
const mangaCommentController = require("../controllers/manga-comment-controller");

// Routes for manga comments
router.get(
  "/manga/:manga_id/comments",
  mangaCommentController.getMangaComments
);
router.post(
  "/manga/:manga_id/comments",
  mangaCommentController.postMangaComment
);
router.put(
  "/manga/:manga_id/comment/:comment_id",
  mangaCommentController.updateMangaComment
);
router.delete(
  "/manga/:manga_id/comment/:comment_id",
  mangaCommentController.deleteMangaComment
);

module.exports = router;
