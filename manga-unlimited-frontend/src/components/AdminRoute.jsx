import PropTypes from "prop-types";
import { Navigate } from "react-router-dom";
import { useAuth } from "../authState";

/**
 * Admin Route Component
 * @returns {JSX.Element} Admin Route Component
 */
const AdminRoute = ({ children }) => {
  const { user } = useAuth();

  if (!user) {
    return <Navigate to="/login" />;
  }

  if (!user?.isAdmin) {
    return <Navigate to="/not-authorized" />;
  }

  return children;
};

export default AdminRoute;

AdminRoute.propTypes = {
  children: PropTypes.node,
};
