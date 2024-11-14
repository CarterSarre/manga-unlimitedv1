import React, { useState } from "react";
import { fetchData } from "../../utils/apiUtils";
import { useNavigate } from "react-router-dom";
import { validateCoverImageUrl } from "../../utils/validator";

const AddNewManga = () => {
  const apiUrl = import.meta.env.VITE_API_KEY; // Get API URL from environment variable
  const [formData, setFormData] = useState({
    title: "",
    author: "",
    genre: "",
    synopsis: "",
    publishDate: "",
    coverImage: "",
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

    // Validate cover image URL
    if (!validateCoverImageUrl(formData.coverImage)) {
      setError("Cover image URL must end with .jpg, .jpeg, or .png");
      return;
    }

    try {
      const options = {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify(formData),
      };

      const manga = await fetchData(`${apiUrl}/manga`, options);

      setError("");
      setSuccess("Manga added successfully!");

      setTimeout(() => {
        navigate(`/manga/${manga.manga.manga_id}`);
      }, 2000);
    } catch (error) {
      console.error("Error:", error);
      setError(error.message || "An error occurred while adding the manga.");
    }
  };

  return (
    <div className="add-new-manga-wrapper">
      <form onSubmit={handleSubmit}>
        <h1>Add New Manga</h1>

        <div className="manga-input-box">
          <label>Title:</label>
          <input
            type="text"
            name="title"
            value={formData.title}
            onChange={handleChange}
            required
          />
        </div>
        <div className="manga-input-box">
          <label>Author:</label>
          <input
            type="text"
            name="author"
            value={formData.author}
            onChange={handleChange}
            required
          />
        </div>
        <div className="manga-input-box">
          <label>Genres:</label>
          <input
            type="text"
            name="genre"
            value={formData.genre}
            onChange={handleChange}
            required
          />
        </div>
        <div className="manga-input-box">
          <label>Synopsis:</label>
          <textarea
            name="synopsis"
            value={formData.synopsis}
            onChange={handleChange}
            required
          ></textarea>
        </div>
        <div className="manga-input-box">
          <label>Publish Date:</label>
          <input
            type="date"
            name="publishDate"
            value={formData.publishDate}
            onChange={handleChange}
            required
          />
        </div>
        <div className="manga-input-box">
          <label>Cover Image URL:</label>
          <input
            type="url"
            name="coverImage"
            value={formData.coverImage}
            onChange={handleChange}
            required
          />
        </div>

        {success && <p className="success">{success}</p>}

        {error && <p className="error">{error}</p>}

        <button type="submit">Add Manga</button>
      </form>
    </div>
  );
};

export default AddNewManga;
