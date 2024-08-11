import React, { useState, useEffect } from "react";
import { format, parseISO } from "date-fns";
import { useAuth } from "../authContext";
import { useNavigate } from "react-router-dom";
import { SlArrowLeft, SlArrowRight } from "react-icons/sl";

const Collection = () => {
  const apiUrl = import.meta.env.VITE_API_KEY;
  const [mangaCollection, setMangaCollection] = useState([]);
  const [error, setError] = useState(null);
  const [filters, setFilters] = useState({
    title: "",
    genre: "",
    sortBy: "title",
    sortOrder: "ASC",
    page: 1,
    limit: 8,
  });
  const [totalPages, setTotalPages] = useState(1);
  const navigate = useNavigate();
  const { user } = useAuth();

  const fetchCollection = async () => {
    try {
      const query = new URLSearchParams(filters).toString();
      const response = await fetch(
        `${apiUrl}/collection/${user.user_id}?${query}`
      );
      if (response.ok) {
        const data = await response.json();
        setMangaCollection(data.manga);
        setTotalPages(data.totalPages);
      } else {
        const errorData = await response.json();
        setError(errorData.error);
      }
    } catch (error) {
      console.error("Error fetching collection:", error);
      setError("Error fetching collection");
    }
  };

  useEffect(() => {
    const query = new URLSearchParams(navigate.search);
    const title = query.get("title") || "";
    const genre = query.get("genre") || "";
    const sortBy = query.get("sortBy") || "title";
    const sortOrder = query.get("sortOrder") || "ASC";
    const page = parseInt(query.get("page"), 10) || 1;
    const limit = parseInt(query.get("limit"), 10) || 8;

    setFilters({
      title,
      genre,
      sortBy,
      sortOrder,
      page,
      limit,
    });
  }, [navigate.search]);

  useEffect(() => {
    fetchCollection();
  }, [filters]);

  const handleFilterChange = (e) => {
    const { name, value } = e.target;
    setFilters((prevFilters) => ({
      ...prevFilters,
      [name]: value,
      page: 1,
    }));
  };

  const handlePageChange = (newPage) => {
    setFilters((prevFilters) => ({
      ...prevFilters,
      page: newPage,
    }));
  };

  const handleMangaClick = (manga_id) => {
    navigate(`/manga/${manga_id}`);
  };

  const formatDate = (dateString) => {
    const date = parseISO(dateString);
    return format(date, "MMMM do, yyyy");
  };

  return (
    <div className="collection-wrapper">
      <h1>Your Manga Collection</h1>
      {error && <p className="error">{error}</p>}

      <div className="filters-wrapper">
        <input
          type="text"
          name="title"
          placeholder="Search by title"
          value={filters.title}
          onChange={handleFilterChange}
        />
        <select
          name="genre"
          value={filters.genre}
          onChange={handleFilterChange}
        >
          <option value="">All Genres</option>
          <option value="Action">Action</option>
          <option value="Adventure">Adventure</option>
          <option value="Comedy">Comedy</option>
          <option value="Historical">Historical</option>
          <option value="Fantasy">Fantasy</option>
          <option value="Supernatural">Supernatural</option>
          <option value="Superhero">Superhero</option>
        </select>
        <select
          name="sortBy"
          value={filters.sortBy}
          onChange={handleFilterChange}
        >
          <option value="title">Title</option>
          <option value="publish_Date">Publish Date</option>
        </select>
        <select
          name="sortOrder"
          value={filters.sortOrder}
          onChange={handleFilterChange}
        >
          <option value="ASC">ASC</option>
          <option value="DESC">DESC</option>
        </select>
      </div>

      {mangaCollection.length === 0 &&
      filters.title === "" &&
      filters.genre === "" ? (
        <div className="no-manga-message">
          <p>No manga in your collection yet.</p>
          <button onClick={() => navigate("/browse")} className="browse-button">
            Browse Manga
          </button>
        </div>
      ) : mangaCollection.length === 0 ? (
        <div className="no-manga-message">
          <p>No manga match your filters.</p>
        </div>
      ) : (
        <>
          <div className="manga-grid">
            {mangaCollection.map((manga) => (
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
            ))}
          </div>

          {totalPages > 1 && (
            <div className="pagination-container">
              <div className="pagination">
                <button
                  onClick={() => handlePageChange(filters.page - 1)}
                  disabled={filters.page === 1}
                >
                  <SlArrowLeft />
                </button>
                {Array.from({ length: totalPages }, (_, i) => i + 1).map(
                  (pageNum) => (
                    <button
                      key={pageNum}
                      onClick={() => handlePageChange(pageNum)}
                      className={filters.page === pageNum ? "active" : ""}
                    >
                      {pageNum}
                    </button>
                  )
                )}
                <button
                  onClick={() => handlePageChange(filters.page + 1)}
                  disabled={filters.page === totalPages}
                >
                  <SlArrowRight />
                </button>
              </div>
            </div>
          )}
        </>
      )}
    </div>
  );
};

export default Collection;
