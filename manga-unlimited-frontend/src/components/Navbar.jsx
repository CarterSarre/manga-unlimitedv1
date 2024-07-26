import { Link, useNavigate } from "react-router-dom";
import React, { useState, useRef, useEffect } from "react";
import "../styles/navbar.css";
import { FaSearch } from "react-icons/fa";

export default function Navbar() {
  const [isLoggedIn, setIsLoggedIn] = useState(true);
  const [input, setInput] = useState("");
  const [searchResults, setSearchResults] = useState([]);
  const [showDropdown, setShowDropdown] = useState(false);
  const navigate = useNavigate();
  const dropdownRef = useRef(null);

  const logout = () => {
    setIsLoggedIn(false);
  };

  const fetchManga = (value) => {
    fetch("http://localhost:3000/api/search")
      .then((response) => response.json())
      .then((json) => {
        console.log(json);
      });
  };

  const handleChange = (value) => {
    setInput(value);
    fetchManga(value);
  };

  const toggleDropdown = () => {
    setShowDropdown(!showDropdown);
  };

  const handleClickOutside = (event) => {
    if (dropdownRef.current && !dropdownRef.current.contains(event.target)) {
      setShowDropdown(false);
    }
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
            <Link to="/" className="site-title">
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
        <div className="nav-search-wrapper">
          <FaSearch className="nav-search-icon" />
          <input
            type="text"
            placeholder="Search"
            className="nav-search"
            value={input}
            onChange={(e) => handleChange(e.target.value)}
          />
        </div>
      </div>
      <div className="nav-right">
        <div className="profile-container">
          {isLoggedIn ? (
            <div className="profile-menu" ref={dropdownRef}>
              <button onClick={toggleDropdown} className="profile-button">
                Profile
              </button>
              {showDropdown && (
                <div className="dropdown">
                  <Link to="/profile">View Profile</Link>
                  <Link to="/collection">View Collection</Link>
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
