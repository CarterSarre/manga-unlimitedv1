import React from "react";
import { Link } from "react-router-dom";
import "../styles/NotFound.css";

const NotAuthorized = () => {
  return (
    <div className="not-found-wrapper">
      <h1>403 - Unauthorized</h1>
      <p>Sorry, you do not have permission to access this page.</p>
      <Link to="/">Go to Home</Link>
    </div>
  );
};

export default NotAuthorized;
