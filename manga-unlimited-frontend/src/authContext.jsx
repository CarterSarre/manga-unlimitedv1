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

    if (token && storedUsername && storedUserId) {
      setUser({
        token: token,
        username: storedUsername,
        user_id: storedUserId,
      });
    }
    setLoading(false);
  }, []);

  const login = (token, userId, username) => {
    localStorage.setItem("token", token);
    localStorage.setItem("user_id", userId);
    localStorage.setItem("username", username);

    setUser({ token, username, user_id: userId });
    navigate("/home");
  };

  const logout = () => {
    localStorage.removeItem("token");
    localStorage.removeItem("user_id");
    localStorage.removeItem("username");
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
