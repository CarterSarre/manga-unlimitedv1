import React, { useEffect, useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import "../styles/Home.css";
import { useAuth } from "../authContext";
const Home = () => {
  const apiUrl = import.meta.env.VITE_API_KEY;
  const [featuredManga, setFeaturedManga] = useState([]);
  const { user } = useAuth();
  const navigate = useNavigate();

  useEffect(() => {
    console.log(user);
    fetch(`${apiUrl}/featured`)
      .then((response) => response.json())
      .then((data) => setFeaturedManga(data));
  }, []);

  const handleMangaClick = (manga_id) => {
    navigate(`/manga/${manga_id}`);
  };

  return (
    <div className="home">
      <h1>Welcome to Manga Unlimited!</h1>
      <h2>Featured Manga</h2>

      {user && user.isAdmin && (
        <Link to="/edit-featured-manga" className="edit-featured-manga">
          Edit
        </Link>
      )}

      <div className="featured-manga-grid">
        {featuredManga.map((manga) => (
          <div
            key={manga.Manga.manga_id}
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
