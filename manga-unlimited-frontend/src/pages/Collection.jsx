import React, { useState, useEffect } from "react";
import { useNavigate } from "react-router-dom";
import { useAuth } from "../authContext";

const Collection = () => {
  const [mangaCollection, setMangaCollection] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const navigate = useNavigate();
  const { user } = useAuth();

  useEffect(() => {
    const fetchCollection = async () => {
      if (user.user_id) {
        try {
          const response = await fetch(
            `http://localhost:3000/api/collection/${user.user_id}`
          );
          if (response.ok) {
            const data = await response.json();
            setMangaCollection(data);
          } else {
            throw new Error("Error fetching collection");
          }
        } catch (error) {
          console.error("Error fetching collection:", error);
          setError("Error fetching collection");
        } finally {
          setLoading(false);
        }
      } else {
        // Handle the case where the user is not logged in
        setError("User is not logged in");
      }
    };

    fetchCollection();
  }, [user, navigate]);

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
