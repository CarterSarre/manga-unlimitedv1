import React, { useEffect, useState } from "react";
import { fetchData } from "../../utils/apiUtils";
import { useNavigate } from "react-router-dom";
import "./FeaturedManga.css";

const EditFeaturedManga = () => {
  const apiUrl = import.meta.env.VITE_API_KEY;
  const [featuredManga, setFeaturedManga] = useState([]);
  const [allManga, setAllManga] = useState([]);
  const [updatedFeaturedManga, setUpdatedFeaturedManga] = useState([]);
  const navigate = useNavigate();
  const [success, setSuccess] = useState("");
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(true);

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
        setLoading(false);
      } catch (error) {
        console.error("Failed to fetch manga data:", error);
        setError(error.message || "Failed to load manga data.");
      }
    };

    fetchFeaturedMangaData();
  }, [apiUrl]);

  const handleMangaChange = (index, mangaId) => {
    const updatedList = [...updatedFeaturedManga];
    updatedList[index] = mangaId;
    setUpdatedFeaturedManga(updatedList);
  };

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

  return (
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
                {allManga.map((manga) => (
                  <option
                    key={manga.manga_id}
                    value={manga.manga_id}
                    disabled={
                      updatedFeaturedManga.includes(manga.manga_id) &&
                      updatedFeaturedManga[index] !== manga.manga_id
                    }
                  >
                    {manga.title}
                  </option>
                ))}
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
