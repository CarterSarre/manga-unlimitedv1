import React from "react";
import { Link } from "react-router-dom";
import "./ErrorPages.css";

/**
 * Not Found Component
 * @returns {JSX.Element} Not Found Component
 */
const NotFound = () => {
  return (
    <div className="not-found-wrapper">
      <h1>404 - Not Found</h1>
      <p>Sorry, the page you are looking for does not exist.</p>
      <Link to="/home">Go to Homepage</Link>
    </div>
  );
};

export default NotFound;
