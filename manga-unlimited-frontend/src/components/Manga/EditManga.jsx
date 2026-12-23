import { useState, useEffect } from "react";
import { fetchData } from "../../utils/apiUtils";
import { useParams, useNavigate } from "react-router-dom";
import { validateCoverImageUrl } from "../../utils/validator";
import CircularProgress from "@mui/material/CircularProgress";

const EditManga = () => {
  const apiUrl = import.meta.env.VITE_API_KEY; // Get API URL from environment variable
  const [formData, setFormData] = useState({
    title: "",
    author: "",
    genre: "",
    synopsis: "",
    publishDate: "",
    coverImage: "",
  }); // State for form data
  const [mangaTitle, setMangaTitle] = useState(""); // State for manga title
  const [success, setSuccess] = useState(""); // State for success message
  const [error, setError] = useState(""); // State for error message
  const { id } = useParams(); // Get manga ID from URL params
  const navigate = useNavigate(); // Use navigate hook from react-router-dom
  const [loading, setLoading] = useState(true); // State for loading

  // Fetch manga data
  useEffect(() => {
    const fetchMangaData = async () => {
      try {
        const manga = await fetchData(`${apiUrl}/manga/${id}`);
        setFormData({
          title: manga.title,
          author: manga.author,
          genre: manga.genre,
          synopsis: manga.synopsis,
          publishDate: manga.publish_Date,
          coverImage: manga.cover_image,
        });
        setMangaTitle(manga.title);
      } catch (error) {
        console.error("Error fetching manga data: ", error.message);
        setError(error.message || "Failed to load manga data.");
      } finally {
        setLoading(false);
      }
    };

    fetchMangaData();
  }, [id, apiUrl]);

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
        method: "PUT",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify(formData),
      };

      await fetchData(`${apiUrl}/manga/${id}`, options);

      setError("");
      setSuccess("Manga updated successfully!");

      setTimeout(() => {
        navigate(`/manga/${id}`);
      }, 2000);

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
      setError(error.message || "An error occurred while adding the manga.");
    }
  };

  return loading ? (
    <CircularProgress />
  ) : (
    <div className="edit-manga-wrapper">
      <form onSubmit={handleSubmit}>
        <h1>Edit {mangaTitle}</h1>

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

        <button type="submit">Update Manga</button>
        <button
          type="button"
          className="back-to-manga"
          onClick={() => navigate(`/manga/${id}`)}
        >
          Back to Manga Page
        </button>
      </form>
    </div>
  );
};

export default EditManga;
