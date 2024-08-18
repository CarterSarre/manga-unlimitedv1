import React, { useState, useEffect } from "react";
import { fetchData } from "../../utils/apiUtils";
import "./Forum.css";
import { Navigate, useNavigate } from "react-router-dom";

const Forum = () => {
  const apiUrl = import.meta.env.VITE_API_KEY;

  const [forumPosts, setForumPosts] = useState([]);
  const [totalPages, setTotalPages] = useState(1);
  const [error, setError] = useState("");
  const navigate = useNavigate();

  useEffect(() => {
    const fetchForumPosts = async () => {
      try {
        // Fetch forum posts
        const forumPosts = await fetchData(`${apiUrl}/forum-post`);
        setForumPosts(forumPosts);
      } catch (error) {
        console.error("Error fetching data:", error);
        setError(error.message || "Failed to fetch data.");
      }
    };

    fetchForumPosts();
  }, []);

  return (
    <div className="forum-wrapper">
      <div className="forum-wrapper-header">
        <h1>Forum</h1>
        <button onClick={() => navigate("/create-forum-post")}>
          Create Forum Post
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
              <h2>{post.title}</h2>
              <span className="comment-date">
                {new Date(post.date_posted).toLocaleString("en-US", {
                  year: "numeric",
                  month: "short",
                  day: "numeric",
                  hour: "numeric",
                  minute: "numeric",
                  hour12: true,
                })}
              </span>
            </div>
            <i>
              Posted by: {post.User.username}
              {post.User.isAdmin && (
                <span className="admin-label"> (Admin) </span>
              )}
              :{" "}
            </i>
            <p>{post.description.slice(0, 100)}...</p>
          </div>
        ))}
      </div>
      {totalPages > 1 && (
        <div className="pagination-container">
          <div className="pagination">
            <button
              onClick={() => handlePageChange(filters.page - 1)}
              disabled={filters.page === 1}
            >
              <SlArrowLeft />
            </button>
            {Array.from({ length: totalPages }, (_, i) => i + 1).map(
              (pageNum) => (
                <button
                  key={pageNum}
                  onClick={() => handlePageChange(pageNum)}
                  className={filters.page === pageNum ? "active" : ""}
                >
                  {pageNum}
                </button>
              )
            )}
            <button
              onClick={() => handlePageChange(filters.page + 1)}
              disabled={filters.page === totalPages}
            >
              <SlArrowRight />
            </button>
          </div>
        </div>
      )}
    </div>
  );
};

export default Forum;
