import { Link, useNavigate } from "react-router-dom";
import React, { useState } from "react";
import "../styles/navbar.css";

export default function Navbar() {
  const [isLoggedIn, setIsLoggedIn] = useState(true);
  const [searchQuery, setSearchQuery] = useState("");
  const navigate = useNavigate();

  const logout = () => {
    setIsLoggedIn(false);
  };

  const handleSearch = (e) => {
    e.preventDefault();
    navigate(`/browse?title=${encodeURIComponent(searchQuery)}`); // Encoding the query to handle special characters
  };

  return (
    <nav className="nav">
      <div className="nav-left">
        <Link to="/" className="site-title">
          Manga Unlimited
        </Link>
        <ul>
          <li>
            <Link to="/browse">Browse</Link>
          </li>
          <li>
            <Link to="/forum">Forum</Link>
          </li>
        </ul>
      </div>
      <div className="nav-middle">
        <form onSubmit={handleSearch}>
          <input
            type="text"
            placeholder="Search..."
            className="nav-search"
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
          />
        </form>
      </div>
      <div>
        {isLoggedIn ? (
          <>
            <Link to="/profile">Profile</Link>
            <button onClick={logout}>Logout</button>
          </>
        ) : (
          <Link to="/login">Login</Link>
        )}
      </div>
    </nav>
  );
}
