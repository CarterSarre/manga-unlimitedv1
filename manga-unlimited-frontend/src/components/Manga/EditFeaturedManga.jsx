import React, { useEffect, useState } from "react";
import { fetchData } from "../../utils/apiUtils";
import { useNavigate } from "react-router-dom";
import "./FeaturedManga.css";
import CircularProgress from "@mui/material/CircularProgress";

const EditFeaturedManga = () => {
  const apiUrl = import.meta.env.VITE_API_KEY; // Get API URL from environment variable
  const [featuredManga, setFeaturedManga] = useState([]); // State for featured manga
  const [allManga, setAllManga] = useState([]); // State for all manga
  const [updatedFeaturedManga, setUpdatedFeaturedManga] = useState([]); // State for updated featured manga
  const navigate = useNavigate(); // Use navigate hook from react-router-dom
  const [success, setSuccess] = useState(""); // State for success message
  const [error, setError] = useState(""); // State for error message
  const [loading, setLoading] = useState(true); // State for loading state

  // Fetch featured manga and all manga data
  useEffect(() => {
    const fetchFeaturedMangaData = async () => {
      setLoading(true);
      try {
        const featuredMangaResponse = await fetchData(`${apiUrl}/featured`);

        const allMangaResponse = await fetchData(`${apiUrl}/manga`);

        setFeaturedManga(featuredMangaResponse);
        setAllManga(allMangaResponse);

        setUpdatedFeaturedManga(
          featuredMangaResponse.map((manga) => manga.manga_id)
        );
      } catch (error) {
        console.error("Failed to fetch manga data:", error);
        setError(error.message || "Failed to load manga data.");
      } finally {
        setLoading(false);
      }
    };

    fetchFeaturedMangaData();
  }, [apiUrl]);

  // Handle manga change
  const handleMangaChange = (index, mangaId) => {
    const updatedList = [...updatedFeaturedManga];
    updatedList[index] = mangaId;
    setUpdatedFeaturedManga(updatedList);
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
        body: JSON.stringify({ featuredManga: updatedFeaturedManga }),
      };
      await fetchData(`${apiUrl}/edit-featured-manga`, options);
      setSuccess("Updated the featured manga successfully");
      setTimeout(() => {
        navigate(`/`);
      }, 2000);
    } catch (error) {
      console.error("Error updating featured manga:", error);
      setError("Failed to update featured manga.");
    }
  };

  return loading ? (
    <CircularProgress />
  ) : (
    <div className="edit-featured-wrapper">
      <form onSubmit={handleSubmit}>
        <h1>Edit Weekly Featured Manga</h1>
        <div className="edit-featured-grid">
          {updatedFeaturedManga.map((mangaId, index) => (
            <div key={index} className="manga-input-box">
              <label htmlFor={`manga-${index}`}>
                Featured Manga #{index + 1}
              </label>
              <select
                id={`manga-${index}`}
                value={mangaId}
                onChange={(e) => handleMangaChange(index, e.target.value)}
              >
                {allManga.map((manga, index) => {
                  const isFeatured = updatedFeaturedManga.includes(
                    manga.manga_id
                  );
                  return (
                    <option
                      key={manga.manga_id}
                      value={manga.manga_id}
                      disabled={isFeatured}
                      selected={updatedFeaturedManga[index] === manga.manga_id}
                    >
                      {manga.title}
                    </option>
                  );
                })}
              </select>
            </div>
          ))}
        </div>

        {success && <p className="success">{success}</p>}

        {error && <p className="error">{error}</p>}

        <button type="submit">Update Featured Manga</button>
        <button onClick={() => navigate("/")}>Back to Home</button>
      </form>
    </div>
  );
};

export default EditFeaturedManga;
