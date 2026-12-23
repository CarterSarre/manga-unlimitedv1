import { useState, useEffect, useCallback } from "react";
import { Link, useNavigate } from "react-router-dom";
import { SlArrowLeft, SlArrowRight } from "react-icons/sl";
import { formatDate } from "../../utils/formatDate";
import { useAuth } from "../../authState";
import "./Browse.css";
import { fetchData } from "../../utils/apiUtils";
import CircularProgress from "@mui/material/CircularProgress";

/**
 * Browse component
 * @returns {JSX.Element}
 */
const Browse = () => {
  const apiUrl = import.meta.env.VITE_API_KEY; // Get API URL from environment variable
  const [mangaList, setMangaList] = useState([]); // State for manga list
  const [loading, setLoading] = useState(true); // State for loading state
  const [error, setError] = useState(null); // State for error message
  const [filters, setFilters] = useState({
    // State for filters
    title: "",
    genre: "",
    sortBy: "title",
    sortOrder: "ASC",
    page: 1,
    limit: 8,
  });
  const [totalPages, setTotalPages] = useState(1); // State for total number of pages
  const navigate = useNavigate(); // Use navigate hook from react-router-dom
  const { user } = useAuth(); // Use auth context from authContext.js

  // Fetch manga data
  const fetchManga = useCallback(async () => {
    try {
      const query = new URLSearchParams(filters).toString();
      const mangaData = await fetchData(`${apiUrl}/browse?${query}`);
      setMangaList(mangaData.manga);
      setTotalPages(mangaData.totalPages);
    } catch (error) {
      console.error("Error fetching manga:", error);
      setError(
        error.message || "Failed to fetch manga. Please try again later."
      );
    } finally {
      setLoading(false);
    }
  }, [apiUrl, filters]);

  // Update filters based on URL parameters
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

  // Fetch manga data when filters change
  useEffect(() => {
    fetchManga();
  }, [fetchManga]);

  // Handle filter change
  const handleFilterChange = (e) => {
    const { name, value } = e.target;
    setFilters((prevFilters) => ({
      ...prevFilters,
      [name]: value,
      page: 1,
    }));
  };

  // Handle page change
  const handlePageChange = (newPage) => {
    setFilters((prevFilters) => ({
      ...prevFilters,
      page: newPage,
    }));

    window.scrollTo({
      top: 0,
      behavior: "smooth",
    });
  };

  // Handle manga click
  const handleMangaClick = (manga_id) => {
    navigate(`/manga/${manga_id}`);
  };

  // Handle image error
  const onImageError = (e) => {
    e.target.src =
      "https://mangaunlimitedimages.blob.core.windows.net/manga-covers/no-image-available.png";
  };

  return loading ? (
    <CircularProgress />
  ) : (
    <div className="browse-wrapper">
      <div className="browse-wrapper-header">
        <h1>Browse Manga</h1>
        {user && user.isAdmin && (
          <Link to="/admin/manga/new" className="add-new-manga">
            Add New Manga
          </Link>
        )}
      </div>

      {error && <p className="error">{error}</p>}

      {loading ? (
        <p className="loading">Loading manga...</p>
      ) : (
        <>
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
              <option value="title-asc">Name A - Z</option>
              <option value="title-desc">Name Z - A</option>
              <option value="publish-date-newest">Newest to Oldest</option>
              <option value="publish-date-oldest">Oldest to Newest</option>
              <option value="rating-high-to-low">Rating High to Low</option>
              <option value="rating-low-to-high">Rating Low to High</option>
            </select>
          </div>

          {mangaList.length > 0 ? (
            <div className="manga-grid">
              {mangaList.map((manga) => (
                <div
                  key={manga.manga_id}
                  className="manga-item"
                  onClick={() => handleMangaClick(manga.manga_id)}
                >
                  <img
                    src={manga.cover_image}
                    onError={onImageError}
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
          ) : (
            <div className="no-manga-message">
              <p>No manga match your filters.</p>
            </div>
          )}

          {totalPages > 1 && (
            <div className="pagination-container">
              <div className="pagination">
                <button
                  className="pagination-button-left"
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
                  className="pagination-button-right"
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

export default Browse;
