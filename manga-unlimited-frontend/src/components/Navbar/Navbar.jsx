import React, { useState, useRef, useEffect } from "react";
import { Link, useNavigate, useLocation } from "react-router-dom";
import { FaSearch, FaBars, FaUserCircle } from "react-icons/fa";
import BurgerMenu from "./BurgerMenu";
import ProfileMenu from "./ProfileMenu";
import { formatDate } from "../../utils/formatDate";
import { useAuth } from "../../authContext";
import "./Navbar.css";

/**
 * Navbar Component
 * @returns {JSX.Element} Navbar Component
 */
export default function Navbar() {
  const apiUrl = import.meta.env.VITE_API_KEY; // Get API URL from environment variable
  const navigate = useNavigate(); // Use navigate hook from react-router-dom
  const location = useLocation(); // Use location hook from react-router-dom
  const { user, logout } = useAuth(); // Get user from auth context
  const [input, setInput] = useState(""); // State for search input
  const [searchResults, setSearchResults] = useState([]); // State for search results
  const [profileDropdown, setProfileDropdown] = useState(false); // State for profile dropdown
  const [profileIconDropdown, setProfileIconDropdown] = useState(false); // State for profile icon dropdown
  const [searchDropdown, setSearchDropdown] = useState(false); // State for search dropdown
  const [showBurgerMenu, setShowBurgerMenu] = useState(false); // State for burger menu
  const searchWrapperRef = useRef(null); // Reference for search wrapper
  const searchDropdownRef = useRef(null); // Reference for search dropdown
  const profileDropdownRef = useRef(null); // Reference for profile dropdown
  const profileIconDropdownRef = useRef(null); // Reference for profile icon dropdown
  const burgerDropdownRef = useRef(null); // Reference for burger dropdown

  const isLoggedIn = !!user; // Check if user is logged in

  // Fetch search results
  const fetchManga = (value) => {
    fetch(`${apiUrl}/search?title=${value}`)
      .then((response) => response.json())
      .then((json) => {
        setSearchResults(json.slice(0, 5));
        setSearchDropdown(true);
      });
  };

  // Handle search input change
  const handleChange = (value) => {
    setInput(value);
    if (value.trim()) {
      fetchManga(value.trim());
    } else {
      setSearchResults([]);
      setSearchDropdown(false);
    }
  };

  // Handle profile dropdown toggle
  const toggleProfileDropdown = () => {
    setProfileDropdown((prev) => !prev);
  };

  // Handle burger menu toggle
  const toggleBurgerMenu = () => {
    setShowBurgerMenu((prev) => !prev);
  };

  // Handle profile icon dropdown toggle
  const toggleProfileIconDropdown = () => {
    setProfileIconDropdown((prev) => !prev);
  };

  // Handle click outside of dropdowns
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

  // Handle search result click
  const handleSearchResultClick = () => {
    setSearchDropdown(false);
    setInput("");
  };

  // Handle collection click
  const handleCollectionClick = () => {
    if (user && user.user_id) {
      navigate("/user/collection");
    }
  };

  // Handle input focus
  const handleInputFocus = () => {
    if (input) {
      setSearchDropdown(true);
    }
  };

  // Handle document click outside
  useEffect(() => {
    document.addEventListener("mousedown", handleClickOutside);
    return () => {
      document.removeEventListener("mousedown", handleClickOutside);
    };
  }, []);

  // Handle location change
  useEffect(() => {
    setProfileDropdown(false);
    setSearchDropdown(false);
    setShowBurgerMenu(false);
    setProfileIconDropdown(false);
  }, [location]);

  // Handle image error
  const onImageError = (e) => {
    e.target.src =
      "https://mangaunlimitedimages.blob.core.windows.net/manga-covers/no-image-available.png";
  };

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
        <div className="links">
          <ul>
            <li>
              <Link to="/">Manga Unlimited</Link>
            </li>
            <li>
              <Link to="/manga/browse">Browse</Link>
            </li>
            <li>
              <Link to="/forums">Forums</Link>
            </li>
            {isLoggedIn && (
              <li>
                <Link to="/user/collection">Collection</Link>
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
                    onError={onImageError}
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
                  <Link to="/user/profile">Profile</Link>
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
