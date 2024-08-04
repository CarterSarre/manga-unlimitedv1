// src/context/authContext.jsx
import React, { createContext, useContext, useState, useEffect } from "react";
import { useNavigate } from "react-router-dom";

const AuthContext = createContext();

export const AuthProvider = ({ children }) => {
  const [user, setUser] = useState(null);
  const [loading, setLoading] = useState(true);
  const navigate = useNavigate();

  useEffect(() => {
    const token = localStorage.getItem("token");
    const storedUsername = localStorage.getItem("username");
    const storedUserId = localStorage.getItem("user_id");
    const storedIsAdmin = localStorage.getItem("isAdmin");

    if (token && storedUsername && storedUserId && storedIsAdmin !== null) {
      setUser({
        token: token,
        username: storedUsername,
        user_id: storedUserId,
        isAdmin: storedIsAdmin === "true",
      });
    }
    setLoading(false);
  }, []);

  const login = (token, userId, username, isAdmin) => {
    localStorage.setItem("token", token);
    localStorage.setItem("user_id", userId);
    localStorage.setItem("username", username);
    localStorage.setItem("isAdmin", isAdmin.toString());

    setUser({ token, username, user_id: userId, isAdmin });
    navigate("/home");
  };

  const logout = () => {
    localStorage.removeItem("token");
    localStorage.removeItem("user_id");
    localStorage.removeItem("username");
    localStorage.removeItem("isAdmin");
    setUser(null);
    navigate("/home");
  };

  if (loading) {
    return <p>Loading...</p>;
  }

  return (
    <AuthContext.Provider value={{ user, login, logout }}>
      {children}
    </AuthContext.Provider>
  );
};

export const useAuth = () => useContext(AuthContext);
