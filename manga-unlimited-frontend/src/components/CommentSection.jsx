import React, { useState, useEffect, useRef } from "react";
import {
  postComment,
  updateComment,
  deleteComment,
  fetchComments,
} from "../utils/commentIUtils";
import "../styles/CommentSection.css";

const CommentSection = ({ apiUrl, entityId, entityType, user }) => {
  const [commentText, setCommentText] = useState("");
  const [comments, setComments] = useState([]);
  const [confirmDelete, setConfirmDelete] = useState(null);
  const [editingCommentId, setEditingCommentId] = useState(null);
  const [editedComment, setEditedComment] = useState("");
  const [error, setError] = useState("");
  const deleteRef = useRef(null);

  useEffect(() => {
    const loadComments = async () => {
      try {
        const fetchedComments = await fetchComments(
          apiUrl,
          entityId,
          entityType
        );
        setComments(fetchedComments);
      } catch (error) {
        setError(error.message || "Failed to load comments.");
      }
    };

    loadComments();
  }, [apiUrl, entityId, entityType]);

  const handleCommentSubmit = async (e) => {
    e.preventDefault();

    if (!user) {
      navigate("/login");
      return;
    }

    if (commentText.trim()) {
      try {
        await postComment(
          apiUrl,
          entityId,
          user.user_id,
          commentText,
          entityType
        );
        setCommentText("");
        const updatedComments = await fetchComments(
          apiUrl,
          entityId,
          entityType
        );
        setComments(updatedComments);
      } catch (error) {
        setError(error.message);
      }
    }
  };

  const handleSaveEdit = async (commentId, updatedComment) => {
    try {
      const updatedCommentData = await updateComment(
        apiUrl,
        entityId,
        commentId,
        updatedComment,
        entityType
      );
      setComments((prevComments) =>
        prevComments.map((c) =>
          c.comment_id === commentId ? { ...c, ...updatedCommentData } : c
        )
      );
    } catch (error) {
      console.error("Error saving comment edit:", error);
      setError(error.message || "Failed to save comment edit.");
    }
  };

  const handleConfirmDeleteClick = async (commentId) => {
    if (confirmDelete === commentId) {
      try {
        await deleteComment(apiUrl, entityId, commentId, entityType);
        setComments((prevComments) =>
          prevComments.filter((comment) => comment.comment_id !== commentId)
        );
        setConfirmDelete(null);
      } catch (error) {
        console.error("Error deleting comment:", error);
        setError("An error occurred while trying to delete the comment.");
      }
    } else {
      setConfirmDelete(commentId);
    }
  };

  const handleEditClick = (comment) => {
    setConfirmDelete(null);
    setEditingCommentId(comment.comment_id);
    setEditedComment(comment.comment);
  };

  const handleCancelEditClick = (comment) => {
    setEditingCommentId(null);
    setEditedComment(comment.comment);
  };

  const handleSaveClick = (comment) => {
    if (editedComment.trim() === "") {
      setError("Comment cannot be empty!");
      return;
    }

    setError("");

    if (editedComment !== comment.comment) {
      handleSaveEdit(comment.comment_id, editedComment);
    }

    setEditingCommentId(null);
  };

  const handleDeleteClick = (commentId) => {
    if (confirmDelete === commentId) {
      handleConfirmDeleteClick(commentId);
      setConfirmDelete(null);
    } else {
      setEditingCommentId(null);
      setConfirmDelete(commentId);
    }
  };

  const handleCancelDeleteClick = () => {
    setConfirmDelete(null);
  };

  return (
    <div className="enitity-comments-wrapper">
      <h2>Comments</h2>

      <div className="comments-wrapper">
        <form onSubmit={handleCommentSubmit}>
          <textarea
            value={commentText}
            onChange={(e) => {
              if (e.target.value.length <= 255) {
                setCommentText(e.target.value);
              }
            }}
            placeholder="Write a comment..."
            rows="4"
            className="comment-input"
            maxLength={255}
          />
          <button type="submit" className="comment-submit-button">
            {user ? "Post Comment" : "Login to post comment"}
          </button>
        </form>

        <div className="comments-list">
          {comments.map((comment, index) => (
            <div key={index} className="comment-item">
              <div className="comment-header">
                <strong>
                  {comment.User.username}
                  {comment.User.isAdmin && (
                    <span className="admin-label"> (Admin) </span>
                  )}
                  :{" "}
                  {editingCommentId === comment.comment_id ? (
                    <>
                      <textarea
                        type="text"
                        value={editedComment}
                        onChange={(e) => {
                          if (e.target.value.length <= 255) {
                            setEditedComment(e.target.value);
                            setError("");
                          }
                        }}
                        rows="4"
                        className="comment-input"
                        maxLength={255}
                      />
                      {error && <p className="error">{error}</p>}
                    </>
                  ) : (
                    <strong>{comment.comment}</strong>
                  )}
                </strong>
                <span className="comment-date">
                  {new Date(comment.date_posted).toLocaleString("en-US", {
                    year: "numeric",
                    month: "short",
                    day: "numeric",
                    hour: "numeric",
                    minute: "numeric",
                    hour12: true,
                  })}
                </span>
              </div>
              {(user && user.isAdmin) ||
              (user && user.user_id == comment.user_id) ? (
                <div className="comment-actions" ref={deleteRef}>
                  {editingCommentId === comment.comment_id ? (
                    <>
                      <button onClick={() => handleSaveClick(comment)}>
                        Save
                      </button>
                      <button onClick={() => handleCancelEditClick(comment)}>
                        Cancel
                      </button>
                    </>
                  ) : (
                    <button onClick={() => handleEditClick(comment)}>
                      Edit
                    </button>
                  )}
                  {confirmDelete === comment.comment_id ? (
                    <>
                      <button
                        onClick={() => handleDeleteClick(comment.comment_id)}
                        className="confirm-delete"
                      >
                        Confirm Delete
                      </button>
                      <button
                        onClick={handleCancelDeleteClick}
                        className="cancel-delete"
                      >
                        Cancel
                      </button>
                    </>
                  ) : (
                    <button
                      onClick={() => handleDeleteClick(comment.comment_id)}
                      className="delete"
                    >
                      Delete
                    </button>
                  )}
                </div>
              ) : null}
            </div>
          ))}
        </div>
      </div>
    </div>
  );
};

export default CommentSection;
