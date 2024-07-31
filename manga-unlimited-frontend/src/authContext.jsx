// authContext.jsx
import React, { createContext, useContext, useState, useEffect } from "react";

const AuthContext = createContext();

export const AuthProvider = ({ children }) => {
  const [user, setUser] = useState(null);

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
  }, []);

  const login = (token, userId, username) => {
    localStorage.setItem("token", token);
    localStorage.setItem("user_id", userId);
    localStorage.setItem("username", username);

    setUser({ token, username, user_id: userId });
    window.location.href = "/home";
  };

  const logout = () => {
    localStorage.removeItem("token");
    localStorage.removeItem("user_id");
    localStorage.removeItem("username");
    setUser(null);
    window.location.href = "/home";
  };

  return (
    <AuthContext.Provider value={{ user, login, logout }}>
      {children}
    </AuthContext.Provider>
  );
};

export const useAuth = () => useContext(AuthContext);
