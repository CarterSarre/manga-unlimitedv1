import React, { useState, useEffect } from "react";
import { fetchData } from "../../utils/apiUtils";
import { useParams, useNavigate } from "react-router-dom";
import { useAuth } from "../../authContext";

const EditForumPost = () => {
  const apiUrl = import.meta.env.VITE_API_KEY;
  const { user } = useAuth();
  const { id } = useParams();
  const [success, setSuccess] = useState("");
  const [error, setError] = useState("");
  const navigate = useNavigate();

  const [formData, setFormData] = useState({
    user_id: user.user_id,
    title: "",
    description: "",
  });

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
      }
    };

    fetchPostData();
  }, [id, apiUrl, user.user_id, user.isAdmin, navigate]);

  const handleChange = (e) => {
    const { name, value } = e.target;
    setFormData({ ...formData, [name]: value });
  };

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

      const post = await fetchData(`${apiUrl}/forum-post`, options);

      setError("");
      setSuccess("Forum post created successfully!");

      setTimeout(() => {
        navigate(`/forum-post/${id}`);
      }, 2000);
    } catch (error) {
      console.error("Error:", error);
      setError("An error occurred while adding the manga.");
    }
  };

  return (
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
