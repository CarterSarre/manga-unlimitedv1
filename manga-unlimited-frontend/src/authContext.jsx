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
    localStorage.setItem("isAdmin", isAdmin.toString());

    setUser({ token, username, user_id: userId, email, isAdmin });
    navigate("/");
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
    return <p>Loading...</p>;
  }

  return (
    <AuthContext.Provider value={{ user, login, logout, updateUser }}>
      {children}
    </AuthContext.Provider>
  );
};

export const useAuth = () => useContext(AuthContext);
