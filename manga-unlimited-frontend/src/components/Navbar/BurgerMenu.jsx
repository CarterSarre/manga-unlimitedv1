import PropTypes from "prop-types";
import { Link } from "react-router-dom";
import "./Navbar.css";

/**
 * Burger Menu Component
 * @returns {JSX.Element} Burger Menu Component
 */
export default function BurgerMenu({ isLoggedIn, handleCollectionClick }) {
  return (
    <div className="burger-menu-content">
      {isLoggedIn ? (
        <>
          <ul>
            <li>
              <Link to="/">Manga Unlimited</Link>
            </li>
            <li>
              <Link to="/manga/browse">Browse</Link>
            </li>
            <li>
              <Link to="/forums">Forum</Link>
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
              <Link to="/">Manga Unlimited</Link>
            </li>
            <li>
              <Link to="/manga/browse">Browse</Link>
            </li>
            <li>
              <Link to="/forums">Forum</Link>
            </li>
          </ul>
        </>
      )}
    </div>
  );
}

BurgerMenu.propTypes = {
  isLoggedIn: PropTypes.bool,
  handleCollectionClick: PropTypes.func.isRequired,
};
