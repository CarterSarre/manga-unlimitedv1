import React, { useState, useEffect } from "react";
import { useParams } from "react-router-dom";
import { format, parseISO } from "date-fns";

const Manga = () => {
  const { id } = useParams();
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
      {/* Add more details as needed */}
    </div>
  );
};

export default Manga;
