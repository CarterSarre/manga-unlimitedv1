// Login.jsx
import React, { useState } from "react";
import { FaUser, FaLock } from "react-icons/fa";
import { useAuth } from "../authContext";
import "../styles/authentication.css";

const Login = () => {
  const apiUrl = import.meta.env.VITE_API_KEY;
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const { login } = useAuth();

  const handleSubmit = async (event) => {
    event.preventDefault();

    try {
      const response = await fetch(`${apiUrl}/api/login`, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({ email, password }),
      });

      if (response.ok) {
        const data = await response.json();
        login(data.token, data.user_id, data.username);
      } else {
        const errorData = await response.json();
        setError(errorData.error);
      }
    } catch (error) {
      console.error("Error logging in:", error);
      setError("An error occurred. Please try again.");
    }
  };

  return (
    <div className="login-wrapper">
      <form onSubmit={handleSubmit}>
        <h1>Login</h1>

        <div className="input-box">
          <input
            type="email"
            placeholder="Email"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            required
          />
          <FaUser className="icon" />
        </div>

        <div className="input-box">
          <input
            type="password"
            placeholder="Password"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            required
          />
          <FaLock className="icon" />
        </div>

        {error && <p className="error">{error}</p>}

        <button type="submit">Login</button>

        <div className="forgot">
          <a href="/forgot-password">Forgot password?</a>
        </div>

        <div className="register">
          <p>
            Don't have an account? <a href="/register">Register Now!</a>
          </p>
        </div>
      </form>
    </div>
  );
};

export default Login;
