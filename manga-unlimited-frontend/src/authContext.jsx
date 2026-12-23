import PropTypes from "prop-types";
import { useState, useEffect } from "react";
import { useNavigate } from "react-router-dom";
import CircularProgress from "@mui/material/CircularProgress";

import { AuthContext } from "./authState";

/**
 * Auth Context Provider
 * @returns {JSX.Element} Auth Context Provider
 */
export const AuthProvider = ({ children }) => {
  const [user, setUser] = useState(null); // State for user
  const [loading, setLoading] = useState(true); // State for loading
  const navigate = useNavigate(); // Use navigate hook to navigate to the login page

  useEffect(() => {
    const token = localStorage.getItem("token");
    const storedUsername = localStorage.getItem("username");
    const storedUserId = localStorage.getItem("user_id");
    const storedEmail = localStorage.getItem("email");
    const storedIsAdmin = localStorage.getItem("isAdmin");

    if (
      token &&
      storedUsername &&
      storedUserId &&
      storedEmail &&
      storedIsAdmin !== null
    ) {
      setUser({
        token: token,
        username: storedUsername,
        user_id: storedUserId,
        email: storedEmail,
        isAdmin: storedIsAdmin === "true",
      });
    }
    setLoading(false);
  }, []);

  const updateUser = (newUser) => {
    setUser(newUser);
  };

  const login = (token, userId, username, email, isAdmin) => {
    localStorage.setItem("token", token);
    localStorage.setItem("user_id", userId);
    localStorage.setItem("username", username);
    localStorage.setItem("email", email);
    localStorage.setItem("isAdmin", (isAdmin || false).toString());

    setUser({ token, username, user_id: userId, email, isAdmin });
  };

  const logout = () => {
    localStorage.removeItem("token");
    localStorage.removeItem("user_id");
    localStorage.removeItem("username");
    localStorage.removeItem("email");
    localStorage.removeItem("isAdmin");
    setUser(null);
    navigate("/");
  };

  if (loading) {
    return <CircularProgress />;
  }

  return (
    <AuthContext.Provider value={{ user, login, logout, updateUser }}>
      {children}
    </AuthContext.Provider>
  );
};



AuthProvider.propTypes = {
  children: PropTypes.node,
};
