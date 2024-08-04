import React, { useEffect, useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import "../styles/home.css";
import { useAuth } from "../authContext";
const Home = () => {
  const [featuredManga, setFeaturedManga] = useState([]);
  const { user } = useAuth();
  const navigate = useNavigate();

  useEffect(() => {
    console.log(user);
    fetch("http://localhost:3000/api/featured")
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
        {featuredManga.map((item) => (
          <div
            key={item.Manga.manga_id}
            className="featured-manga-item"
            onClick={() => handleMangaClick(item.Manga.manga_id)}
          >
            <img
              src={item.Manga.cover_image}
              alt={item.Manga.title}
              className="manga-cover"
            />
            <h3>{item.Manga.title}</h3>
          </div>
        ))}
      </div>
    </div>
  );
};

export default Home;
