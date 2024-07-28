import { Link, useNavigate } from "react-router-dom";
import React, { useState, useRef, useEffect } from "react";
import "../styles/navbar.css";
import { FaSearch } from "react-icons/fa";
import { format, parseISO } from "date-fns";

export default function Navbar() {
  const [isLoggedIn, setIsLoggedIn] = useState(true);
  const [input, setInput] = useState("");
  const [searchResults, setSearchResults] = useState([]);
  const [showDropdown, setShowDropdown] = useState(false);
  const [searchDropdown, setSearchDropdown] = useState(false);
  const navigate = useNavigate();
  const searchWrapperRef = useRef(null);
  const searchDropdownRef = useRef(null);
  const profileDropdownRef = useRef(null);

  const logout = () => {
    setIsLoggedIn(false);
    window.location.href = "/home";
  };

  const fetchManga = (value) => {
    fetch(`http://localhost:3000/api/search?title=${value}`)
      .then((response) => response.json())
      .then((json) => {
        setSearchResults(json.slice(0, 5));
        setSearchDropdown(true);
      });
  };

  const handleChange = (value) => {
    setInput(value);
    if (value) {
      fetchManga(value);
    } else {
      setSearchResults([]);
      setSearchDropdown(false);
    }
  };

  const toggleDropdown = () => {
    setShowDropdown(!showDropdown);
  };

  const handleClickOutside = (event) => {
    // Check if the click is outside the search dropdown and profile dropdown
    if (
      searchDropdownRef.current &&
      !searchDropdownRef.current.contains(event.target) &&
      !searchWrapperRef.current.contains(event.target)
    ) {
      setSearchDropdown(false);
    }

    if (
      profileDropdownRef.current &&
      !profileDropdownRef.current.contains(event.target)
    ) {
      setShowDropdown(false);
    }
  };

  const handleInputFocus = () => {
    if (input) {
      setSearchDropdown(true);
    }
  };

  const formatDate = (dateString) => {
    const date = parseISO(dateString);
    return format(date, "MMMM do, yyyy");
  };

  useEffect(() => {
    document.addEventListener("mousedown", handleClickOutside);
    return () => {
      document.removeEventListener("mousedown", handleClickOutside);
    };
  }, []);

  return (
    <nav className="nav">
      <div className="nav-left">
        <ul>
          <li>
            <Link to="/home" className="site-title">
              Manga Unlimited
            </Link>
          </li>
          <li>
            <Link to="/browse">Browse</Link>
          </li>
          <li>
            <Link to="/forum">Forum</Link>
          </li>
          {isLoggedIn && (
            <li>
              <Link to="/collection">Collection</Link>
            </li>
          )}
        </ul>
      </div>
      <div className="nav-middle">
        <div className="nav-search-wrapper" ref={searchWrapperRef}>
          <FaSearch className="nav-search-icon" />
          <input
            type="text"
            placeholder="Search"
            className="nav-search"
            value={input}
            onChange={(e) => handleChange(e.target.value)}
            onFocus={handleInputFocus}
          />
          {searchDropdown && searchResults.length > 0 && (
            <div className="search-dropdown" ref={searchDropdownRef}>
              {searchResults.map((result, index) => (
                <a
                  href={`/manga/${result.manga_id}`}
                  key={index}
                  className="search-result-item"
                >
                  <img
                    src={result.cover_image}
                    alt={result.title}
                    className="result-cover"
                  />
                  <div className="result-info">
                    <span className="result-title">{result.title}</span>
                    <span className="result-author">
                      Author: {result.author}
                    </span>
                    <span className="result-publish-date">
                      Published: {formatDate(result.publish_Date)}
                    </span>
                  </div>
                </a>
              ))}
            </div>
          )}
        </div>
      </div>
      <div className="nav-right">
        <div className="profile-container">
          {isLoggedIn ? (
            <div className="profile-menu" ref={profileDropdownRef}>
              <button onClick={toggleDropdown} className="profile-button">
                Profile
              </button>
              {showDropdown && (
                <div className="dropdown">
                  <a href="/profile">View Profile</a>
                  <a href="/collection">View Collection</a>
                  <button onClick={logout}>Logout</button>
                </div>
              )}
            </div>
          ) : (
            <Link to="/login" className="login-link">
              Login
            </Link>
          )}
        </div>
      </div>
    </nav>
  );
}
