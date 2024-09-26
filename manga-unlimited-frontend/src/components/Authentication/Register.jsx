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

const Register = () => {
  const apiUrl = import.meta.env.VITE_API_KEY;
  const navigate = useNavigate();
  const [username, setUsername] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [passwordConfirm, setPasswordConfirm] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [showPasswordConfirm, setShowPasswordConfirm] = useState(false);
  const [isButtonDisabled, setIsButtonDisabled] = useState(true);
  const [error, setError] = useState("");
  const [success, setSuccess] = useState("");
  const [loading, setLoading] = useState(false);
  const { user, login } = useAuth();

  useEffect(() => {
    if (user) {
      setTimeout(() => {
        navigate("/");
      }, 1000);
    }
  }, [user, navigate]);

  useEffect(() => {
    const isFormValid = username && email && password && passwordConfirm;
    setIsButtonDisabled(!isFormValid);
  }, [username, email, password, passwordConfirm]);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setLoading(true);

    const handleValidationError = (errorMessage) => {
      setError(errorMessage);
      setLoading(false);
    };

    if (!validateUsername(username)) {
      handleValidationError(
        "Username must be 3-15 characters long and can only contain letters, numbers, and underscores."
      );
      return;
    }

    if (!validateEmail(email)) {
      handleValidationError("Email is invalid.");
      return;
    }

    if (!validatePassword(password)) {
      handleValidationError(
        "Password must be at least 8 characters long and can only contain letters, numbers, and underscores."
      );
      return;
    }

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
