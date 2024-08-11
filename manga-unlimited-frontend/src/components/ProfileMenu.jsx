import React, { useEffect, useRef } from "react";
import { Link } from "react-router-dom";
import "../styles/Navbar.css";

export default function ProfileMenu({
  isLoggedIn,
  handleCollectionClick,
  logout,
}) {
  return (
    <div className="profile-menu-content">
      {isLoggedIn ? (
        <>
          <ul>
            <li>
              <Link to="/profile">Profile</Link>
            </li>
            <li>
              <button onClick={handleCollectionClick}>Collection</button>
            </li>
            <li>
              <button onClick={logout}>Logout</button>
            </li>
          </ul>
        </>
      ) : (
        <>
          <ul>
            <li>
              <Link to="/login">Login</Link>
            </li>
            <li>
              <Link to="/register">Register</Link>
            </li>
          </ul>
        </>
      )}
    </div>
  );
}
