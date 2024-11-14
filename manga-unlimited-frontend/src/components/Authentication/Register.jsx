import React, { useState, useEffect } from "react";
import { FaUser, FaLock, FaEye, FaEyeSlash } from "react-icons/fa";
import { Link, useNavigate } from "react-router-dom";
import { useAuth } from "../../authContext";
import { fetchData } from "../../utils/apiUtils";
import {
  validateEmail,
  validateUsername,
  validatePassword,
  validatePasswordMatch,
} from "../../utils/validator";
import "./Authentication.css";

/**
 * Register Component
 * @returns {JSX.Element} Register Component
 */
const Register = () => {
  const apiUrl = import.meta.env.VITE_API_KEY; // Get API URL from environment variable
  const navigate = useNavigate(); // Use navigate hook from react-router-dom
  const [username, setUsername] = useState(""); // State for username input
  const [email, setEmail] = useState(""); // State for email input
  const [password, setPassword] = useState(""); // State for password input
  const [passwordConfirm, setPasswordConfirm] = useState(""); // State for password confirmation input
  const [showPassword, setShowPassword] = useState(false); // State for password visibility
  const [showPasswordConfirm, setShowPasswordConfirm] = useState(false); // State for password confirmation visibility
  const [isButtonDisabled, setIsButtonDisabled] = useState(true); // State for button disabled state
  const [error, setError] = useState(""); // State for error message
  const [success, setSuccess] = useState(""); // State for success message
  const [loading, setLoading] = useState(false); // State for loading state
  const { user, login } = useAuth(); // Use auth context from authContext.js

  // Use useEffect hook to check if user is logged in
  useEffect(() => {
    if (user) {
      setTimeout(() => {
        navigate("/");
      }, 1000);
    }
  }, [user, navigate]);

  // Validate form inputs
  useEffect(() => {
    const isFormValid = username && email && password && passwordConfirm;
    setIsButtonDisabled(!isFormValid);
  }, [username, email, password, passwordConfirm]);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setLoading(true);

    // Handle validation error
    const handleValidationError = (errorMessage) => {
      setError(errorMessage);
      setLoading(false);
    };

    // Validate username
    if (!validateUsername(username)) {
      handleValidationError(
        "Username must be 3-15 characters long and can only contain letters, numbers, and underscores."
      );
      return;
    }

    // Validate email
    if (!validateEmail(email)) {
      handleValidationError("Email is invalid.");
      return;
    }

    // Validate password
    if (!validatePassword(password)) {
      handleValidationError(
        "Password must be at least 8 characters long and can only contain letters, numbers, and underscores."
      );
      return;
    }

    // Validate password confirmation
    if (!validatePasswordMatch(password, passwordConfirm)) {
      handleValidationError("Passwords do not match.");
      return;
    }

    try {
      setError("");

      const options = {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          username,
          email,
          password,
          password_confirm: passwordConfirm,
        }),
      };

      const user = await fetchData(`${apiUrl}/register`, options);

      setSuccess("Login successful! Redirecting...");
      setTimeout(() => {
        login(user.token, user.user_id, user.username, user.isAdmin);
        navigate("/");
      }, 1000);
    } catch (error) {
      console.error("Error registering: ", error);
      setError(error.message || "An error occurred. Please try again.");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="register-wrapper">
      <form onSubmit={handleSubmit}>
        <h1>Register</h1>

        <div className="input-box">
          <input
            type="text"
            placeholder="Username"
            value={username}
            onChange={(e) => setUsername(e.target.value)}
            required
            disabled={loading}
          />
          <FaUser className="icon" />
        </div>

        <div className="input-box">
          <input
            type="email"
            placeholder="Email"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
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
          >
            {showPassword ? <FaEyeSlash /> : <FaEye />}
          </button>
        </div>

        <div className="input-box">
          <input
            type={showPasswordConfirm ? "text" : "password"}
            placeholder="Confirm Password"
            value={passwordConfirm}
            onChange={(e) => setPasswordConfirm(e.target.value)}
            required
            disabled={loading}
          />
          <FaLock className="icon" />
          <button
            type="button"
            className="toggle-password-visibility"
            onClick={() => setShowPasswordConfirm(!showPasswordConfirm)}
          >
            {showPasswordConfirm ? <FaEyeSlash /> : <FaEye />}
          </button>
        </div>

        {success && <p className="success">{success}</p>}

        {error && <p className="error">{error}</p>}

        <button type="submit" disabled={isButtonDisabled}>
          {loading ? "Registering..." : "Register"}
        </button>

        <div className="login">
          <p>
            Already have an account? <Link to="/login">Login</Link>
          </p>
        </div>
      </form>
    </div>
  );
};

export default Register;
