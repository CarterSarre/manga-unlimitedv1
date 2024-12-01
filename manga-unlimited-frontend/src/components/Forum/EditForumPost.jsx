import React, { useState, useEffect } from "react";
import { fetchData } from "../../utils/apiUtils";
import { useParams, useNavigate } from "react-router-dom";
import { useAuth } from "../../authContext";
import CircularProgress from "@mui/material/CircularProgress";

/**
 * Edit Forum Post Component
 * @returns {JSX.Element} Edit Forum Post Component
 */
const EditForumPost = () => {
  const apiUrl = import.meta.env.VITE_API_KEY; // Get API URL from environment variable
  const { user } = useAuth(); // Get user from auth context
  const { id } = useParams(); // Get post ID from URL params
  const [success, setSuccess] = useState(""); // State for success message
  const [error, setError] = useState(""); // State for error message
  const [loading, setLoading] = useState(true); // State for loading
  const navigate = useNavigate(); // Use navigate hook from react-router-dom
  const [formData, setFormData] = useState({
    user_id: user.user_id,
    title: "",
    description: "",
  }); // State for form data

  // Fetch post data
  useEffect(() => {
    const fetchPostData = async () => {
      try {
        const post = await fetchData(`${apiUrl}/forum-post/${id}`);

        if (post.user_id != user.user_id && !user.isAdmin) {
          navigate("/not-authorized");
          return;
        }

        setFormData({
          user_id: post.user_id,
          title: post.title,
          description: post.description,
        });
      } catch (error) {
        console.error("Failed to fetch post data:", error);
        setError("Failed to load post data.");
      } finally {
        setLoading(false);
      }
    };

    fetchPostData();
  }, [id, apiUrl, user.user_id, user.isAdmin, navigate]);

  // Handle form change
  const handleChange = (e) => {
    const { name, value } = e.target;
    setFormData({ ...formData, [name]: value });
  };

  // Handle form submission
  const handleSubmit = async (e) => {
    e.preventDefault();

    try {
      const options = {
        method: "PUT",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify(formData),
      };

      await fetchData(`${apiUrl}/forum-post/${id}`, options);

      setError("");
      setSuccess("Forum post edited successfully!");

      setTimeout(() => {
        navigate(`/forums/${id}`);
      }, 2000);
    } catch (error) {
      console.error("Error:", error);
      setError(error.message || "An error occurred while editting forum post.");
    }
  };

  return loading ? (
    <CircularProgress />
  ) : (
    <div className="add-new-post-wrapper">
      <form onSubmit={handleSubmit}>
        <h1>Update Forum Post</h1>

        <div className="post-input-box">
          <label>Title:</label>
          <input
            type="text"
            name="title"
            value={formData.title}
            onChange={handleChange}
            required
          />
        </div>
        <div className="post-input-box">
          <label>Description:</label>
          <textarea
            type="textarea"
            name="description"
            value={formData.description}
            onChange={handleChange}
            required
          />
        </div>

        {success && <p className="success">{success}</p>}

        {error && <p className="error">{error}</p>}

        <button type="submit">Update Forum Post</button>
      </form>
    </div>
  );
};

export default EditForumPost;
