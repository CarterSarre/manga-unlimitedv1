import React, { useState, useEffect } from "react";
import { FaUser, FaLock, FaEye, FaEyeSlash } from "react-icons/fa";
import { Link, useNavigate } from "react-router-dom";
import { useAuth } from "../../authContext";
import { fetchData } from "../../utils/apiUtils";
import "./Authentication.css";

const Login = () => {
  const apiUrl = import.meta.env.VITE_API_KEY;
  const navigate = useNavigate();
  const [identifier, setIdentifier] = useState("");
  const [password, setPassword] = useState("");
  const [success, setSuccess] = useState("");
  const [error, setError] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [isButtonDisabled, setIsButtonDisabled] = useState(true);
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
    const isFormValid = identifier && password;
    setIsButtonDisabled(!isFormValid);
  }, [identifier, password]);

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
