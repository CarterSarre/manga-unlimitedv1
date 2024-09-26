import React, { useState } from "react";
import { fetchData } from "../../utils/apiUtils";
import { useNavigate } from "react-router-dom";
import { useAuth } from "../../authContext";

const CreateForumPost = () => {
  const apiUrl = import.meta.env.VITE_API_KEY;
  const { user } = useAuth();

  const [formData, setFormData] = useState({
    user_id: user.user_id,
    title: "",
    description: "",
  });
  const [success, setSuccess] = useState("");
  const [error, setError] = useState("");
  const navigate = useNavigate();

  const handleChange = (e) => {
    const { name, value } = e.target;
    setFormData({ ...formData, [name]: value });
  };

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
      setError("An error occurred while adding the manga.");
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
