import React, { useEffect, useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import { fetchData } from "../../utils/apiUtils";
import "./Home.css";
import { useAuth } from "../../authContext";
import CircularProgress from "@mui/material/CircularProgress";

/**
 * Home Component
 * @returns {JSX.Element} Home Component
 */
const Home = () => {
  const apiUrl = import.meta.env.VITE_API_KEY; // Get API URL from environment variable
  const [featuredManga, setFeaturedManga] = useState([]); // State for featured manga
  const [error, setError] = useState(null); // State for error message
  const { user } = useAuth(); // Get user from auth context
  const [loading, setLoading] = useState(true); // State for loading
  const navigate = useNavigate(); // Use navigate hook from react-router-dom

  // Fetch featured manga
  useEffect(() => {
    const fetchFeaturedManga = async () => {
      try {
        const featuredManga = await fetchData(`${apiUrl}/featured`);
        setFeaturedManga(featuredManga);
      } catch (error) {
        console.error("Error fetching data:", error);
        setError("Error loading featured manga. Please try again later.");
      } finally {
        setLoading(false);
      }
    };

    fetchFeaturedManga();
  }, []);

  // Handle manga click
  const handleMangaClick = (manga_id) => {
    navigate(`/manga/${manga_id}`);
  };

  return loading ? (
    <CircularProgress />
  ) : (
    <div className="home">
      <h1>Welcome to Manga Unlimited!</h1>
      <h2>Featured Manga</h2>

      {user && user.isAdmin && (
        <Link to="/admin/manga/featured/edit" className="edit-featured-manga">
          Edit
        </Link>
      )}

      {!loading && featuredManga.length === 0 && (
        <div className="no-manga-message">
          <p className="error">{error}</p>
        </div>
      )}
      <div className="featured-manga-grid">
        {featuredManga.map((manga) => (
          <div
            key={manga.Manga.manga_id}
            data-manga-id={manga.Manga.manga_id}
            className="featured-manga-item"
            onClick={() => handleMangaClick(manga.Manga.manga_id)}
          >
            <img
              src={manga.Manga.cover_image}
              alt={manga.Manga.title}
              className="manga-cover"
            />
            <h3>{manga.Manga.title}</h3>
          </div>
        ))}
      </div>
    </div>
  );
};

export default Home;
