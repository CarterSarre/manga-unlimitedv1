import { useState, useEffect, } from "react";
import { fetchData } from "../../utils/apiUtils";
import { useParams, useNavigate } from "react-router-dom";
import { useAuth } from "../../authState";
import CommentSection from "../CommentSection/CommentSection";
import ForumPostDeleteModal from "../../modals/ForumPostDeleteModal";
import { formatDistanceToNow } from "date-fns";
import { FaTrash, FaPencilAlt } from "react-icons/fa";
import CircularProgress from "@mui/material/CircularProgress";

/**
 * Forum Post Component
 * @returns {JSX.Element} Forum Post Component
 */
const ForumPost = () => {
  const apiUrl = import.meta.env.VITE_API_KEY; // Get API URL from environment variable
  const { id } = useParams(); // Get post ID from URL params
  const { user } = useAuth(); // Get user from auth context
  const navigate = useNavigate(); // Use navigate hook from react-router-dom
  const [isModalOpen, setIsModalOpen] = useState(false); // State for modal open state
  const [post, setPost] = useState(null); // State for post
  const [success, setSuccess] = useState(""); // State for success message
  const [error, setError] = useState(""); // State for error message
  const [loading, setLoading] = useState(true); // State for loading

  // Fetch post data
  useEffect(() => {
    const fetchForumPostDetails = async () => {
      try {
        const postDetails = await fetchData(`${apiUrl}/forum-post/${id}`);
        setPost(postDetails);
      } catch (error) {
        console.error("Error fetching data:", error);
        setError(error.message || "Failed to fetch data.");
        if (error.message && error.message.includes("not found")) {
          navigate("/404");
        }
      } finally {
        setLoading(false);
      }
    };

    fetchForumPostDetails();
  }, [id, apiUrl, navigate]);

  // Handle forum post delete
  const handleDeleteForumPost = async () => {
    try {
      const options = {
        method: "DELETE",
      };

      await fetchData(`${apiUrl}/forum-post/${id}`, options);
      setSuccess("Forum post deleted successfully");
      setTimeout(() => {
        navigate(`/forums`);
      }, 2000);
    } catch (error) {
      console.error("Error deleting forum post: ", error.message);
      setError(error.message || "Failed to delete forum post.");
    } finally {
      setIsModalOpen(false);
    }
  };

  // Handle forum post delete modal open
  const handleOpenModal = () => {
    setIsModalOpen(true);
  };

  // Handle forum post delete modal close
  const handleCloseModal = () => {
    setIsModalOpen(false);
  };

  return loading ? (
    <CircularProgress />
  ) : (
    <div className="forum-post-wrapper">
      {error && <div className="error">{error}</div>}
      {success && <div className="success">{success}</div>}

      <div className="forum-post-item">
        {post && (
          <>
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
              {(user && user.isAdmin) ||
              (user && user.user_id == post.user_id) ? (
                <>
                  <FaPencilAlt
                    className="pencil-icon"
                    onClick={(e) => {
                      e.stopPropagation();
                      navigate(`/forums/edit/${post.post_id}`);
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
            <CommentSection
              apiUrl={apiUrl}
              entityId={id}
              entityType="post"
              user={user}
            />
          </>
        )}

        <ForumPostDeleteModal
          isOpen={isModalOpen}
          onConfirm={handleDeleteForumPost}
          onCancel={handleCloseModal}
        />
      </div>
    </div>
  );
};

export default ForumPost;
