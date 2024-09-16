import React, { useState, useEffect } from "react";
import { fetchData } from "../../utils/apiUtils";
import { useParams, useNavigate } from "react-router-dom";
import { validateCoverImageUrl } from "../../utils/validator";

const EditVolume = () => {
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
  const { id } = useParams();

  const navigate = useNavigate();

  useEffect(() => {
    const fetchVolumeData = async () => {
      try {
        const volume = await fetchData(`${apiUrl}/volume/${id}`);
        setFormData({
          mangaId: volume.manga_id,
          title: volume.title,
          author: volume.author,
          genre: volume.genre,
          synopsis: volume.synopsis,
          publishDate: volume.publish_Date,
          coverImage: volume.cover_image,
        });
      } catch (error) {
        console.error("Failed to fetch volume data:", error);
        setError(error.message || "Failed to load volume data.");
      }
    };

    fetchVolumeData();
  }, [id]);

  const handleChange = (e) => {
    const { name, value } = e.target;
    setFormData({ ...formData, [name]: value });
  };

  const handleSubmit = async (e) => {
    e.preventDefault();

    if (!validateCoverImageUrl(formData.coverImage)) {
      setError("Cover image URL must end with .jpg, .jpeg, or .png");
      return;
    }

    try {
      const options = {
        method: "PUT",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify(formData),
      };

      await fetchData(`${apiUrl}/volume/${id}`, options);

      setError("");
      setSuccess("Volume updated successfully!");

      setTimeout(() => {
        navigate(`/manga/${formData.mangaId}/volume/${id}`);
      }, 2000);
    } catch (error) {
      console.error("Error:", error);
      setError(error.message || "An error occurred while adding the manga.");
    }
  };

  return (
    <div className="add-new-manga-wrapper">
      <form onSubmit={handleSubmit}>
        <h1>Edit {formData.title}</h1>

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

        <button type="submit">Update Volume</button>
        <button
          type="button"
          className="back-to-manga"
          onClick={() => navigate(`/manga/${formData.mangaId}/volume/${id}`)}
        >
          Back to Volume Page
        </button>
      </form>
    </div>
  );
};

export default EditVolume;
