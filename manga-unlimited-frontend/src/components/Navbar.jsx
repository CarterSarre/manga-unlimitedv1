import React, { useState, useRef, useEffect } from "react";
import { Link, useNavigate, useLocation } from "react-router-dom";
import { FaSearch, FaBars, FaUserCircle } from "react-icons/fa";
import BurgerMenu from "./BurgerMenu";
import ProfileMenu from "./ProfileMenu";
import { format, parseISO } from "date-fns";
import { useAuth } from "../authContext";
import "../styles/Navbar.css";

export default function Navbar() {
  const apiUrl = import.meta.env.VITE_API_KEY;
  const navigate = useNavigate();
  const location = useLocation();
  const { user, logout } = useAuth();
  const [input, setInput] = useState("");
  const [searchResults, setSearchResults] = useState([]);
  const [profileDropdown, setProfileDropdown] = useState(false);
  const [profileIconDropdown, setProfileIconDropdown] = useState(false);
  const [searchDropdown, setSearchDropdown] = useState(false);
  const [showBurgerMenu, setShowBurgerMenu] = useState(false);
  const searchWrapperRef = useRef(null);
  const searchDropdownRef = useRef(null);
  const profileDropdownRef = useRef(null);
  const profileIconDropdownRef = useRef(null);
  const burgerDropdownRef = useRef(null);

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

  const formatDate = (dateString) => {
    const date = parseISO(dateString);
    return format(date, "MMMM do, yyyy");
  };

  const toggleProfileDropdown = () => {
    setProfileDropdown(!profileDropdown);
  };

  const toggleBurgerMenu = () => {
    setShowBurgerMenu(!showBurgerMenu);
  };

  const toggleProfileIconDropdown = () => {
    setProfileIconDropdown(!profileIconDropdown);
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

    if (
      burgerDropdownRef.current &&
      !burgerDropdownRef.current.contains(event.target)
    ) {
      setShowBurgerMenu(false);
    }

    if (
      profileIconDropdownRef.current &&
      !profileIconDropdownRef.current.contains(event.target)
    ) {
      setProfileIconDropdown(false);
    }
  };

  const handleSearchResultClick = () => {
    setSearchDropdown(false);
    setInput("");
  };

  const handleCollectionClick = () => {
    if (user && user.user_id) {
      navigate("/collection");
    }
  };

  const handleInputFocus = () => {
    if (input) {
      setSearchDropdown(true);
    }
  };

  useEffect(() => {
    document.addEventListener("mousedown", handleClickOutside);
    return () => {
      document.removeEventListener("mousedown", handleClickOutside);
    };
  }, []);

  useEffect(() => {
    setProfileDropdown(false);
    setSearchDropdown(false);
    setShowBurgerMenu(false);
    setProfileIconDropdown(false);
  }, [location]);

  return (
    <nav className="nav">
      <div className="nav-left">
        <div ref={burgerDropdownRef}>
          <FaBars className="burger-menu-icon" onClick={toggleBurgerMenu} />
          {showBurgerMenu && (
            <BurgerMenu
              isLoggedIn={isLoggedIn}
              handleCollectionClick={handleCollectionClick}
            />
          )}
        </div>
        <div className={`links`}>
          <ul>
            <li>
              <Link to="/home">Manga Unlimited</Link>
            </li>
            <li>
              <Link to="/browse">Browse</Link>
            </li>
            <li>
              <Link to="/forum">Forum</Link>
            </li>
            {isLoggedIn && (
              <li>
                <button onClick={handleCollectionClick}>Collection</button>
              </li>
            )}
          </ul>
        </div>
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
                <Link
                  to={`/manga/${result.manga_id}`}
                  key={index}
                  className="search-result-item"
                  onClick={handleSearchResultClick}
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
                </Link>
              ))}
            </div>
          )}
        </div>
      </div>
      <div className="nav-right">
        <div className="profile-container">
          <div ref={profileIconDropdownRef}>
            <FaUserCircle
              className="profile-menu-icon"
              onClick={toggleProfileIconDropdown}
            />
            {profileIconDropdown && (
              <ProfileMenu
                isLoggedIn={isLoggedIn}
                handleCollectionClick={handleCollectionClick}
                logout={logout}
              />
            )}
          </div>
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
                  <Link to="/profile">Profile</Link>
                  <button onClick={handleCollectionClick}>Collection</button>
                  <button onClick={logout}>Logout</button>
                </div>
              )}
            </div>
          ) : (
            <div className="button-container">
              <Link to="/login">Login</Link>
              <Link to="/register">Register</Link>
            </div>
          )}
        </div>
      </div>
    </nav>
  );
}
