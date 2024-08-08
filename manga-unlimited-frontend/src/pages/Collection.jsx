import React, { useState, useEffect } from "react";
import { format, parseISO } from "date-fns";
import { useAuth } from "../authContext";
import { useNavigate } from "react-router-dom";

const Collection = () => {
  const [mangaCollection, setMangaCollection] = useState([]);
  const [error, setError] = useState(null);
  const navigate = useNavigate();
  const { user } = useAuth();

  useEffect(() => {
    const fetchCollection = async () => {
      try {
        const response = await fetch(
          `http://localhost:3000/api/collection/${user.user_id}`
        );
        if (response.ok) {
          const data = await response.json();
          setMangaCollection(data);
        } else {
          const errorData = await response.json();
          setError(errorData.error);
        }
      } catch (error) {
        console.error("Error fetching collection:", error);
        setError("Error fetching collection");
      }
    };

    fetchCollection();
  }, [user]);

  const handleMangaClick = (manga_id) => {
    navigate(`/manga/${manga_id}`);
  };

  const formatDate = (dateString) => {
    const date = parseISO(dateString);
    return format(date, "MMMM do, yyyy");
  };

  return (
    <div className="collection-page">
      <h1>Your Manga Collection</h1>
      {error && <p>{error}</p>}
      <div className="manga-grid">
        {mangaCollection.length > 0 ? (
          mangaCollection.map((manga) => (
            <div
              key={manga.manga_id}
              className="manga-item"
              onClick={() => handleMangaClick(manga.manga_id)}
            >
              <img
                src={manga.cover_image}
                alt={manga.title}
                className="manga-cover"
              />
              <div className="manga-info">
                <span className="manga-title">{manga.title}</span>
                <span className="manga-author">Author: {manga.author}</span>
                <span className="manga-publish-date">
                  Published: {formatDate(manga.publish_Date)}
                </span>
              </div>
            </div>
          ))
        ) : (
          <p>No manga in your collection.</p>
        )}
      </div>
    </div>
  );
};

export default Collection;
