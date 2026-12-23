import PropTypes from "prop-types";
import { } from "react";
import { Link } from "react-router-dom";
import "./Navbar.css";

/**
 * Profile Menu Component
 * @returns {JSX.Element} Profile Menu Component
 */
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
              <Link to="/user/profile">Profile</Link>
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

ProfileMenu.propTypes = {
  isLoggedIn: PropTypes.bool,
  handleCollectionClick: PropTypes.func.isRequired,
  logout: PropTypes.func.isRequired,
};
