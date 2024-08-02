import React, { useEffect, useRef } from "react";
import { Link } from "react-router-dom";
import "../styles/navbar.css";

export default function BurgerMenu({ isLoggedIn, handleCollectionClick }) {
  return (
    <div className="burger-menu-content">
      {isLoggedIn ? (
        <>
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
            <li>
              <button onClick={handleCollectionClick}>Collection</button>
            </li>
          </ul>
        </>
      ) : (
        <>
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
          </ul>
        </>
      )}
    </div>
  );
}
