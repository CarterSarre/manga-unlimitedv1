import React, { useState, useEffect, useRef } from "react";
import { fetchData } from "../../utils/apiUtils";
import { useParams, useNavigate } from "react-router-dom";
import { useAuth } from "../../authContext";
import CommentSection from "../CommentSection/CommentSection";
import ForumPostDeleteModal from "../../modals/ForumPostDeleteModal";
import { formatDistanceToNow } from "date-fns";
import { FaTrash, FaPencilAlt } from "react-icons/fa";

const ForumPost = () => {
  const apiUrl = import.meta.env.VITE_API_KEY;
  const { id } = useParams();
  const { user } = useAuth();
  const navigate = useNavigate();
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [post, setPost] = useState(null);
  const [success, setSuccess] = useState("");
  const [error, setError] = useState("");

  useEffect(() => {
    const fetchForumPostDetails = async () => {
      try {
        const postDetails = await fetchData(`${apiUrl}/forum-post/${id}`);
        setPost(postDetails);
      } catch (error) {
        console.error("Error fetching data:", error);
        setError(error.message || "Failed to fetch data.");
      }
    };

    fetchForumPostDetails();
  }, [id]);

  const handleDeleteForumPost = async () => {
    try {
      const options = {
        method: "DELETE",
      };

      await fetchData(`${apiUrl}/forum-post/${id}`, options);
      setSuccess("Forum post deleted successfully");
      setTimeout(() => {
        navigate(`/forum`);
      }, 2000);
    } catch (error) {
      console.error("Error deleting forum post: ", error.message);
      setError(error.message || "Failed to delete forum post.");
    } finally {
      setIsModalOpen(false);
    }
  };

  const handleOpenModal = () => {
    setIsModalOpen(true);
  };

  const handleCloseModal = () => {
    setIsModalOpen(false);
  };

  if (!post) return <div>Loading...</div>;

  return (
    <div className="forum-post-wrapper">
      {error && <div className="error">{error}</div>}
      {success && <div className="success">{success}</div>}

      <div className="forum-post-item">
        <div className="post-header">
          <i>
            {post.User.username}
            {post.User.isAdmin && (
              <span className="admin-label"> (Admin) </span>
            )}
            {" • "}
            {formatDistanceToNow(new Date(post.date_posted), {
              addSuffix: true,
            })}
          </i>
          {(user && user.isAdmin) || (user && user.user_id == post.user_id) ? (
            <>
              <FaPencilAlt
                className="pencil-icon"
                onClick={(e) => {
                  e.stopPropagation();
                  navigate(`/edit-forum-post/${post.post_id}`);
                }}
              />
              <FaTrash
                className="trash-icon"
                onClick={(e) => {
                  e.stopPropagation();
                  handleOpenModal(id);
                }}
              />
            </>
          ) : null}
        </div>

        <div className="post-body">
          <h1>{post.title}</h1>
          <p>{post.description}</p>
        </div>
      </div>

      <CommentSection
        apiUrl={apiUrl}
        entityId={id}
        entityType="post"
        user={user}
      />

      <ForumPostDeleteModal
        isOpen={isModalOpen}
        onConfirm={handleDeleteForumPost}
        onCancel={handleCloseModal}
      />
    </div>
  );
};

export default ForumPost;
