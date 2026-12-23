import PropTypes from "prop-types";
import { } from "react";
import { Navigate } from "react-router-dom";
import { useAuth } from "../authState";

/**
 * Private Route Component
 * @returns {JSX.Element} Private Route Component
 */
const PrivateRoute = ({ children }) => {
  const { user } = useAuth();

  return user ? children : <Navigate to="/login" />;
};

export default PrivateRoute;

PrivateRoute.propTypes = {
  children: PropTypes.node,
};
