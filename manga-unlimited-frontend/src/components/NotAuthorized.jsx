import React from "react";
import { Link } from "react-router-dom";
import "../styles/ErrorPages.css";

const NotAuthorized = () => {
  return (
    <div className="not-authorized-wrapper">
      <h1>401 - Unauthorized</h1>
      <p>Sorry, you do not have permission to access this page.</p>
      <Link to="/">Go to Homepage</Link>
    </div>
  );
};

export default NotAuthorized;
