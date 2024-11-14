import React, { useState } from "react";
import { fetchData } from "../../utils/apiUtils";
import { useNavigate } from "react-router-dom";
import { useAuth } from "../../authContext";

/**
 * Create Forum Post Component
 * @returns {JSX.Element} Create Forum Post Component
 */
const CreateForumPost = () => {
  const apiUrl = import.meta.env.VITE_API_KEY; // Get API URL from environment variable
  const { user } = useAuth(); // Get user from auth context
  const [formData, setFormData] = useState({
    user_id: user.user_id,
    title: "",
    description: "",
  }); // State for form data
  const [success, setSuccess] = useState(""); // State for success message
  const [error, setError] = useState(""); // State for error message
  const navigate = useNavigate(); // Use navigate hook from react-router-dom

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
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify(formData),
      };

      const post = await fetchData(`${apiUrl}/forum-post`, options);

      setError("");
      setSuccess("Forum post created successfully!");

      setTimeout(() => {
        navigate(`/forums/${post.post.post_id}`);
      }, 2000);
    } catch (error) {
      console.error("Error:", error);
      setError(error.message || "An error occurred while creating forum post.");
    }
  };

  return (
    <div className="add-new-post-wrapper">
      <form onSubmit={handleSubmit}>
        <h1>Create Forum Post</h1>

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

        <button type="submit">Create Forum Post</button>
        <button onClick={() => navigate("/forums")}>Back to Forums</button>
      </form>
    </div>
  );
};

export default CreateForumPost;
