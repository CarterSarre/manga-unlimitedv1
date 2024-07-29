import React, { useState, useEffect } from "react";
import { useNavigate } from "react-router-dom";

const Collection = () => {
  const [mangaCollection, setMangaCollection] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const navigate = useNavigate();
  const userId = localStorage.getItem("userId"); // Adjust as needed

  useEffect(() => {
    if (!userId) {
      navigate("/login");
      return;
    }

    const fetchCollection = async () => {
      try {
        const response = await fetch(
          `http://localhost:3000/api/collection/${userId}`
        );
        if (response.ok) {
          const data = await response.json();
          setMangaCollection(data);
        } else {
          setError("Failed to fetch collection");
        }
      } catch (error) {
        console.error("Error fetching collection:", error);
        setError("Failed to fetch collection");
      } finally {
        setLoading(false);
      }
    };

    fetchCollection();
  }, [userId, navigate]);

  if (loading) return <p>Loading...</p>;
  if (error) return <p>{error}</p>;

  return (
    <div className="collection-page">
      <h1>Your Manga Collection</h1>
      <div className="manga-grid">
        {mangaCollection.length > 0 ? (
          mangaCollection.map((manga) => (
            <div key={manga.manga_id} className="manga-item">
              <img src={manga.cover_image} alt={manga.title} />
              <h3>{manga.title}</h3>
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
