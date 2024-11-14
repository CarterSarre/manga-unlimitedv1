import React, { useState, useEffect } from "react";
import { FaUser, FaLock, FaEye, FaEyeSlash } from "react-icons/fa";
import { Link, useNavigate } from "react-router-dom";
import { useAuth } from "../../authContext";
import { fetchData } from "../../utils/apiUtils";
import "./Authentication.css";

/**
 * Login Component
 * @returns {JSX.Element} Login Component
 */
const Login = () => {
  const apiUrl = import.meta.env.VITE_API_KEY; // Get API URL from environment variable
  const navigate = useNavigate(); // Use navigate hook from react-router-dom
  const [identifier, setIdentifier] = useState(""); // State for identifier input
  const [password, setPassword] = useState(""); // State for password input
  const [success, setSuccess] = useState(""); // State for success message
  const [error, setError] = useState(""); // State for error message
  const [showPassword, setShowPassword] = useState(false); // State for password visibility
  const [isButtonDisabled, setIsButtonDisabled] = useState(true); // State for button disabled state
  const [loading, setLoading] = useState(false); // State for loading state
  const { user, login } = useAuth(); // Use auth context from authContext.js

  // Redirect to home page if user is already logged in
  useEffect(() => {
    if (user) {
      navigate("/");
    }
  }, [user, navigate]);

  // Validate form inputs
  useEffect(() => {
    const isFormValid = identifier && password;
    setIsButtonDisabled(!isFormValid);
  }, [identifier, password]);

  // Handle form submission
  const handleSubmit = async (event) => {
    event.preventDefault();
    setLoading(true);

    try {
      setError("");

      const options = {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({ identifier, password }),
      };

      const user = await fetchData(`${apiUrl}/login`, options);

      setSuccess("Login successful! Redirecting...");
      setTimeout(() => {
        login(
          user.token,
          user.user_id,
          user.username,
          user.email,
          user.isAdmin
        );
        navigate("/");
      }, 1000);
    } catch (error) {
      console.error("Error logging in:", error);
      setError(error.message || "An error occurred. Please try again.");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="login-wrapper">
      <form onSubmit={handleSubmit}>
        <h1>Login</h1>

        <div className="input-box">
          <input
            type="text"
            placeholder="Email or Username"
            value={identifier}
            onChange={(e) => {
              setIdentifier(e.target.value);
            }}
            required
            disabled={loading}
          />
          <FaUser className="icon" />
        </div>

        <div className="input-box">
          <input
            type={showPassword ? "text" : "password"}
            placeholder="Password"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            required
            disabled={loading}
          />
          <FaLock className="icon" />
          <button
            type="button"
            className="toggle-password-visibility"
            onClick={() => setShowPassword(!showPassword)}
            aria-label="Toggle password visibility"
          >
            {showPassword ? <FaEyeSlash /> : <FaEye />}
          </button>
        </div>

        {success && <p className="success">{success}</p>}

        {error && <p className="error">{error}</p>}

        <button type="submit" disabled={isButtonDisabled || loading}>
          {loading ? "Logging in..." : "Login"}
        </button>

        <div className="forgot">
          <Link to="/forgot-password">Forgot password?</Link>
        </div>

        <div className="register">
          <p>
            Don't have an account? <Link to="/register">Register Now!</Link>
          </p>
        </div>
      </form>
    </div>
  );
};

export default Login;
