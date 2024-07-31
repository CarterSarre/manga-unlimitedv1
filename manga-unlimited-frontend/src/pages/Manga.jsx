import React, { useState, useEffect } from "react";
import { useParams } from "react-router-dom";
import { format, parseISO } from "date-fns";
import { useAuth } from "../authContext";

const Manga = () => {
  const { id } = useParams();
  const { user } = useAuth();
  const [manga, setManga] = useState(null);

  useEffect(() => {
    fetch(`http://localhost:3000/api/manga/${id}`)
      .then((response) => response.json())
      .then((data) => setManga(data))
      .catch((error) => console.error("Error fetching manga:", error));
  }, [id]);

  const formatDate = (dateString) => {
    const date = parseISO(dateString);
    return format(date, "MMMM do, yyyy");
  };

  const addToCollection = async () => {
    if (!user || !user.user_id) {
      setError("User is not logged in.");
      return;
    }

    try {
      const response = await fetch("http://localhost:3000/api/collection", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          userId: user.user_id,
          mangaId: manga.manga_id, // Assuming manga_id is the property in the fetched manga object
        }),
      });

      if (response.ok) {
        alert("Manga added to your collection!");
      } else {
        const errorData = await response.json();
        setError(errorData.error || "Error adding manga to collection.");
      }
    } catch (error) {
      console.error("Error adding manga to collection:", error);
      setError("An error occurred. Please try again.");
    }
  };

  if (!manga) {
    return <div>Loading...</div>;
  }
  return (
    <div className="manga-detail">
      <h1>{manga.title}</h1>
      <img src={manga.cover_image} alt={manga.title} />
      <p>Author: {manga.author}</p>
      <p>Genre: {manga.genre}</p>
      <p>Publish Date: {formatDate(manga.publish_Date)}</p>
      <p>{manga.synopsis}</p>
      <button onClick={addToCollection}>Add to Collection</button>
      {/* Add more details as needed */}
    </div>
  );
};

export default Manga;
