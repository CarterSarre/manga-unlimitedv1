import React, { useContext } from "react";
import { Navigate } from "react-router-dom";
import { useAuth } from "../authContext";

/**
 * Private Route Component
 * @returns {JSX.Element} Private Route Component
 */
const PrivateRoute = ({ children }) => {
  const { user } = useAuth();

  return user ? children : <Navigate to="/login" />;
};

export default PrivateRoute;
