import { useState, useEffect } from "react";
import { useLocation } from "react-router-dom";

const Browse = () => {
  const [mangaList, setMangaList] = useState([]);
  const [error, setError] = useState(null);
  const [filters, setFilters] = useState({
    title: "",
    genre: "",
    sortBy: "",
    sortOrder: "ASC",
  });

  const location = useLocation();

  // Function to fetch manga with filters
  const fetchManga = async () => {
    try {
      const query = new URLSearchParams(filters).toString();
      const response = await fetch(`http://localhost:3000/api/browse?${query}`);
      if (!response.ok) {
        throw new Error(`HTTP error! Status: ${response.status}`);
      }
      const data = await response.json();
      setMangaList(data);
    } catch (error) {
      console.error("Error fetching manga:", error);
      setError("Failed to fetch manga.");
    }
  };

  // Extract query parameters from URL
  useEffect(() => {
    const query = new URLSearchParams(location.search);
    const title = query.get("title") || "";
    const genre = query.get("genre") || "";
    const sortBy = query.get("sortBy") || "";
    const sortOrder = query.get("sortOrder") || "ASC";

    setFilters({
      title,
      genre,
      sortBy,
      sortOrder,
    });
  }, [location.search]);

  // Fetch manga when filters change
  useEffect(() => {
    fetchManga();
  }, [filters]);

  // Handle changes in filter inputs
  const handleFilterChange = (e) => {
    const { name, value } = e.target;
    setFilters((prevFilters) => ({
      ...prevFilters,
      [name]: value,
    }));
  };

  return (
    <div>
      <h1>Browse Manga</h1>
      {error && <p>{error}</p>}

      {/* Filter and Sorting Controls */}
      <div>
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
          {/* Add more genre options as needed */}
        </select>
        <select
          name="sortBy"
          value={filters.sortBy}
          onChange={handleFilterChange}
        >
          <option value="">Sort By</option>
          <option value="title">Title</option>
          <option value="publish_Date">Publish Date</option>
          {/* Add more sorting options as needed */}
        </select>
        <select
          name="sortOrder"
          value={filters.sortOrder}
          onChange={handleFilterChange}
        >
          <option value="ASC">Ascending</option>
          <option value="DESC">Descending</option>
        </select>
      </div>

      <ul>
        {mangaList.map((manga) => (
          <li key={manga.manga_id}>{manga.title}</li>
        ))}
      </ul>
    </div>
  );
};

export default Browse;
