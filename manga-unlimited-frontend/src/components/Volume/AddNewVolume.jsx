import React, { useState, useEffect } from "react";
import { fetchData } from "../../utils/apiUtils";
import { useLocation, useNavigate } from "react-router-dom";
import { validateCoverImageUrl } from "../../utils/validator";

/**
 * Add new volume form
 * @returns {JSX.Element}
 */
const AddNewVolume = () => {
  const apiUrl = import.meta.env.VITE_API_KEY; // Get API URL from environment variable
  const [formData, setFormData] = useState({
    mangaId: "",
    title: "",
    author: "",
    genre: "",
    synopsis: "",
    publishDate: "",
    coverImage: "",
  }); // Form data state
  const [mangaList, setMangaList] = useState([]); // Manga list state
  const [isMangaSelected, setIsMangaSelected] = useState(false); // Manga selection state
  const [success, setSuccess] = useState(""); // Success message state
  const [error, setError] = useState(""); // Error message state
  const location = useLocation(); // Use location hook to get the current URL
  const navigate = useNavigate(); // Use navigate hook to navigate to the manga page

  // Fetch manga list
  useEffect(() => {
    const fetchMangaList = async () => {
      try {
        const manga = await fetchData(`${apiUrl}/manga`);
        setMangaList(manga);
      } catch (error) {
        console.error("Failed to fetch manga list:", error);
        setError(error.message || "Failed to fetch manga list.");
      }
    };

    fetchMangaList();
  }, []);

  // Set form data based on if there is a mangaId in the URL state
  useEffect(() => {
    if (location.state && location.state.mangaId) {
      setFormData({
        ...formData,
        mangaId: location.state.mangaId,
        title: "",
        author: "",
        genre: "",
        synopsis: "",
        publishDate: "",
        coverImage: "",
      });
      setIsMangaSelected(true);
    }
  }, [location.state]);

  // Handle form change
  const handleChange = (e) => {
    const { name, value } = e.target;
    setFormData({ ...formData, [name]: value });
  };

  // Handle form submission
  const handleSubmit = async (e) => {
    e.preventDefault();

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

      await fetchData(`${apiUrl}/volume`, options);
      setError("");
      setSuccess("Volume added successfully!");

      setTimeout(() => {
        navigate(`/manga/${formData.mangaId}`);
      }, 2000);

      setFormData({
        mangaId: isMangaSelected ? formData.mangaId : "",
        title: "",
        author: "",
        genre: "",
        synopsis: "",
        publishDate: "",
        coverImage: "",
      });
    } catch (error) {
      console.error("An error occurred while adding the volume:", error);
      setError(error.message || "Failed to add volume.");
    }
  };

  return (
    <div className="add-new-volume-wrapper">
      <form onSubmit={handleSubmit}>
        <h2>Add New Volume</h2>

        <div className="volume-input-box">
          <label>Manga:</label>
          <select
            name="mangaId"
            value={formData.mangaId}
            onChange={handleChange}
            disabled={isMangaSelected}
            required
            className="manga-dropdown"
          >
            <option value="">Select Manga</option>
            {mangaList.map((manga) => (
              <option key={manga.manga_id} value={manga.manga_id}>
                {manga.title}
              </option>
            ))}
          </select>
        </div>
        <div className="volume-input-box">
          <label>Title:</label>
          <input
            type="text"
            name="title"
            value={formData.title}
            onChange={handleChange}
            required
          />
        </div>
        <div className="volume-input-box">
          <label>Author:</label>
          <input
            type="text"
            name="author"
            value={formData.author}
            onChange={handleChange}
            required
          />
        </div>
        <div className="volume-input-box">
          <label>Genres:</label>
          <input
            type="text"
            name="genre"
            value={formData.genre}
            onChange={handleChange}
            required
          />
        </div>
        <div className="volume-input-box">
          <label>Synopsis:</label>
          <textarea
            name="synopsis"
            value={formData.synopsis}
            onChange={handleChange}
            required
          ></textarea>
        </div>
        <div className="volume-input-box">
          <label>Publish Date:</label>
          <input
            type="date"
            name="publishDate"
            value={formData.publishDate}
            onChange={handleChange}
            required
          />
        </div>
        <div className="volume-input-box">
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
        <button type="submit">Add Volume</button>
        {isMangaSelected && (
          <button
            type="button"
            className="back-to-manga"
            onClick={() => navigate(`/manga/${location.state.mangaId}`)}
          >
            Back to Manga Page
          </button>
        )}
      </form>
    </div>
  );
};

export default AddNewVolume;
