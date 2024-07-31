import React, { useEffect, useState } from "react";
import { useNavigate } from "react-router-dom";
import "../styles/home.css";
const Home = () => {
  const [featuredManga, setFeaturedManga] = useState([]);
  const navigate = useNavigate();

  useEffect(() => {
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
