import React, { useState, useRef, useEffect } from "react";
import { FaSearch } from "react-icons/fa";
import { format, parseISO } from "date-fns";
import { useAuth } from "../authContext";
import "../styles/navbar.css";

export default function Navbar() {
  const apiUrl = import.meta.env.VITE_API_KEY;
  const { user, logout } = useAuth();
  const [input, setInput] = useState("");
  const [searchResults, setSearchResults] = useState([]);
  const [profileDropdown, setProfileDropdown] = useState(false);
  const [searchDropdown, setSearchDropdown] = useState(false);
  const searchWrapperRef = useRef(null);
  const searchDropdownRef = useRef(null);
  const profileDropdownRef = useRef(null);

  const isLoggedIn = !!user;

  const fetchManga = (value) => {
    fetch(`${apiUrl}/api/search?title=${value}`)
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

  const toggleProfileDropdown = () => {
    setProfileDropdown(!profileDropdown);
  };

  const handleClickOutside = (event) => {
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
      setProfileDropdown(false);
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

  const handleCollectionClick = () => {
    if (user && user.user_id) {
      window.location.href = "/collection";
    } else {
      window.location.href = "/login";
    }
  };

  return (
    <nav className="nav">
      <div className="nav-left">
        <ul>
          <li>
            <a href="/home" className="site-title">
              Manga Unlimited
            </a>
          </li>
          <li>
            <a href="/browse">Browse</a>
          </li>
          <li>
            <a href="/forum">Forum</a>
          </li>
          {isLoggedIn && (
            <li>
              <button onClick={handleCollectionClick}>Collection</button>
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
              <button
                onClick={toggleProfileDropdown}
                className="profile-button"
              >
                {user.username}
              </button>
              {profileDropdown && (
                <div className="profile-dropdown">
                  <a href="/profile">Profile</a>
                  <button onClick={handleCollectionClick}>Collection</button>
                  <button onClick={logout}>Logout</button>
                </div>
              )}
            </div>
          ) : (
            <div className="button-container">
              <a href="/login">Login</a>
              <a href="/register">Register</a>
            </div>
          )}
        </div>
      </div>
    </nav>
  );
}
