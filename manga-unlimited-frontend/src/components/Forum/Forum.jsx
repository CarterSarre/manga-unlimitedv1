import React, { useState, useEffect } from "react";
import { fetchData } from "../../utils/apiUtils";
import { SlArrowLeft, SlArrowRight } from "react-icons/sl";
import ForumPostDeleteModal from "../../modals/ForumPostDeleteModal";
import { formatDistanceToNow } from "date-fns";
import "./Forum.css";
import { useAuth } from "../../authContext";
import { useNavigate } from "react-router-dom";
import { FaTrash, FaPencilAlt } from "react-icons/fa";

const Forum = () => {
  const apiUrl = import.meta.env.VITE_API_KEY;
  const { user } = useAuth();

  const [isModalOpen, setIsModalOpen] = useState(false);
  const [forumPosts, setForumPosts] = useState([]);
  const [postToDelete, setPostToDelete] = useState(null);
  const [totalPages, setTotalPages] = useState(1);
  const [currentPage, setCurrentPage] = useState(1);
  const [error, setError] = useState("");
  const navigate = useNavigate();

  useEffect(() => {
    const fetchForumPosts = async () => {
      try {
        // Fetch forum posts
        const response = await fetchData(
          `${apiUrl}/forum-post?page=${currentPage}&limit=10`
        );
        setForumPosts(response.posts);
        setTotalPages(response.totalPages);
      } catch (error) {
        console.error("Error fetching data:", error);
        setError(error.message || "Failed to fetch data.");
      }
    };

    fetchForumPosts();
  }, [currentPage]);

  const handleDeleteForumPost = async () => {
    if (!postToDelete) return;

    try {
      const options = {
        method: "DELETE",
      };

      await fetchData(`${apiUrl}/forum-post/${postToDelete}`, options);

      const updatedPosts = forumPosts.filter(
        (post) => post.post_id !== postToDelete
      );

      if (updatedPosts.length === 0 && currentPage > 1) {
        setCurrentPage((prevPage) => prevPage - 1);
      }

      setPostToDelete(null);
    } catch (error) {
      console.error("Error deleting forum post: ", error.message);
      setError(error.message || "Failed to delete forum post.");
    } finally {
      setIsModalOpen(false);
    }
  };

  const handleOpenModal = (postId) => {
    setPostToDelete(postId);
    setIsModalOpen(true);
  };

  const handleCloseModal = () => {
    setIsModalOpen(false);
    setPostToDelete(null);
  };

  const handlePageChange = (pageNumber) => {
    setCurrentPage(pageNumber);

    window.scrollTo({
      top: 0,
      behavior: "smooth",
    });
  };

  const handleCreatePostClick = () => {
    if (user) {
      navigate("/create-forum-post");
    } else {
      navigate("/login");
    }
  };

  return (
    <div className="forum-wrapper">
      <div className="forum-wrapper-header">
        <h1>Forum</h1>
        <button onClick={handleCreatePostClick}>
          {user ? "Create Forum Post" : "Login to create forum post"}
        </button>
      </div>

      <div className="forum-posts">
        {forumPosts.map((post, index) => (
          <div
            key={index}
            className="forum-post"
            onClick={() => navigate(`/forum-post/${post.post_id}`)}
          >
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
              {user?.isAdmin || user?.user_id == post.user_id ? (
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
                      handleOpenModal(post.post_id);
                    }}
                  />
                </>
              ) : null}
            </div>
            <h2>{post.title}</h2>
            <p>{post.description.slice(0, 100)}...</p>
          </div>
        ))}
      </div>
      {totalPages > 1 && (
        <div className="pagination-container">
          <div className="pagination">
            <button
              onClick={() => handlePageChange(currentPage - 1)}
              disabled={currentPage === 1}
            >
              <SlArrowLeft />
            </button>
            {Array.from({ length: totalPages }, (_, i) => i + 1).map(
              (pageNum) => (
                <button
                  key={pageNum}
                  onClick={() => handlePageChange(pageNum)}
                  className={currentPage === pageNum ? "active" : ""}
                >
                  {pageNum}
                </button>
              )
            )}
            <button
              onClick={() => handlePageChange(currentPage + 1)}
              disabled={currentPage === totalPages}
            >
              <SlArrowRight />
            </button>
          </div>
        </div>
      )}

      <ForumPostDeleteModal
        isOpen={isModalOpen}
        onConfirm={handleDeleteForumPost}
        onCancel={handleCloseModal}
      />
    </div>
  );
};

export default Forum;
