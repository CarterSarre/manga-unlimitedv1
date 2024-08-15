import React, { useState } from "react";
import { fetchData } from "../../utils/apiUtils";

const AddNewManga = () => {
  const apiUrl = import.meta.env.VITE_API_KEY;

  const [formData, setFormData] = useState({
    title: "",
    author: "",
    genre: "",
    synopsis: "",
    publishDate: "",
    coverImage: "",
  });
  const [success, setSuccess] = useState("");
  const [error, setError] = useState("");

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

      await fetchData(`${apiUrl}/manga`, options);

      setError("");
      setSuccess("Manga added successfully!");
      setFormData({
        title: "",
        author: "",
        genre: "",
        synopsis: "",
        publishDate: "",
        coverImage: "",
      });
    } catch (error) {
      console.error("Error:", error);
      setError("An error occurred while adding the manga.");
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
