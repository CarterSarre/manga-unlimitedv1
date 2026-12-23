import PropTypes from "prop-types";
import { useState, useEffect, useRef } from "react";
import {
  postComment,
  updateComment,
  deleteComment,
  fetchComments,
} from "../../utils/commentIUtils";
import { formatDistanceToNow } from "date-fns";
import { useNavigate } from "react-router-dom";
import "./CommentSection.css";
import CommentDeleteModal from "../../modals/CommentDeleteModal";
import { FaTrash, FaPencilAlt } from "react-icons/fa";

/**
 * Comment Section component
 * @returns {JSX.Element}
 */
const CommentSection = ({ apiUrl, entityId, entityType, user }) => {
  const [commentText, setCommentText] = useState(""); // State for comment text
  const [comments, setComments] = useState([]); // State for comments
  const [commentToDelete, setCommentToDelete] = useState(null); // State for comment to delete
  const [editingCommentId, setEditingCommentId] = useState(null); // State for editing comment ID
  const [editedComment, setEditedComment] = useState(""); // State for edited comment
  const [error, setError] = useState(""); // State for error message
  const [isModalOpen, setIsModalOpen] = useState(false); // State for modal open state
  const navigate = useNavigate(); // Use navigate hook from react-router-dom
  const deleteRef = useRef(null); // Reference for delete button

  // Fetch comments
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

  // Handle comment submission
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

  // Handle comment edit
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

  // Handle comment deletion
  const handleDeleteClick = async () => {
    if (!commentToDelete) return;
    try {
      await deleteComment(apiUrl, entityId, commentToDelete, entityType);
      setComments(
        comments.filter((comment) => comment.comment_id !== commentToDelete)
      );
    } catch (error) {
      console.error("Error deleting comment:", error);
      setError("An error occurred while trying to delete the comment.");
    } finally {
      setIsModalOpen(false);
    }
  };

  // Handle comment edit click
  const handleEditClick = (comment) => {
    setEditingCommentId(comment.comment_id);
    setEditedComment(comment.comment);
  };

  // Handle comment edit cancel click
  const handleCancelEditClick = (comment) => {
    setEditingCommentId(null);
    setEditedComment(comment.comment);
  };

  // Handle comment save click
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

  // Handle comment delete modal open
  const handleOpenModal = (postId) => {
    setCommentToDelete(postId);
    setIsModalOpen(true);
  };

  // Handle comment delete modal close
  const handleCloseModal = () => {
    setIsModalOpen(false);
    setCommentToDelete(null);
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

          {error && <p className="error">{error}</p>}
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
                  {" • "}
                  <span className="comment-date">
                    {formatDistanceToNow(new Date(comment.date_posted), {
                      addSuffix: true,
                    })}
                  </span>
                </strong>
                {user?.isAdmin || user?.user_id === comment.user_id ? (
                  <div className="comment-actions" ref={deleteRef}>
                    {editingCommentId === comment.comment_id ? (
                      <>
                        <button
                          className="save-button"
                          onClick={() => handleSaveClick(comment)}
                        >
                          Save
                        </button>
                        <button
                          className="cancel-button"
                          onClick={() => handleCancelEditClick(comment)}
                        >
                          Cancel
                        </button>
                      </>
                    ) : (
                      <FaPencilAlt
                        className="pencil-icon"
                        onClick={() => handleEditClick(comment)}
                      />
                    )}
                    <FaTrash
                      onClick={() => handleOpenModal(comment.comment_id)}
                      className="trash-icon"
                    />
                  </div>
                ) : null}
              </div>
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
                    className="comment-edit-input"
                    maxLength={255}
                  />
                  {error && <p className="error">{error}</p>}
                </>
              ) : (
                <p>{comment.comment}</p>
              )}
            </div>
          ))}
        </div>
      </div>
      <CommentDeleteModal
        isOpen={isModalOpen}
        onConfirm={handleDeleteClick}
        onCancel={handleCloseModal}
      />
    </div>
  );
};

export default CommentSection;

CommentSection.propTypes = {
  apiUrl: PropTypes.string.isRequired,
  entityId: PropTypes.oneOfType([PropTypes.string, PropTypes.number]).isRequired,
  entityType: PropTypes.string.isRequired,
  user: PropTypes.shape({ user_id: PropTypes.oneOfType([PropTypes.string, PropTypes.number]), isAdmin: PropTypes.bool }),
};
