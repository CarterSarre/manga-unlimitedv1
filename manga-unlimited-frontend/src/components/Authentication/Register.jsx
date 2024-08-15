import React, { useState, useEffect } from "react";
import { FaUser, FaLock, FaEye, FaEyeSlash } from "react-icons/fa";
import { Link, useNavigate } from "react-router-dom";
import { useAuth } from "../../authContext";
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
        navigate("/home");
      }, 1000);
    }
  }, [user, navigate]);

  useEffect(() => {
    setIsButtonDisabled(!username || !email || !password || !passwordConfirm);
  }, [username, email, password, passwordConfirm]);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setLoading(true);

    const handleValidationError = (errorMessage) => {
      setError(errorMessage);
      setLoading(false);
    };

    if (username.trim().length < 1) {
      handleValidationError("Username cannot be empty.");
      return;
    }

    if (email.trim().length < 1) {
      handleValidationError("Email cannot be empty.");
      return;
    }

    if (!/^\S+@\S+\.\S+$/.test(email)) {
      handleValidationError("Email is invalid.");
      return;
    }

    if (password !== passwordConfirm) {
      handleValidationError("Passwords do not match.");
      return;
    }

    if (!/^[a-zA-Z0-9_]{8,}$/.test(password)) {
      handleValidationError(
        "Password must be at least 8 characters long and can only contain letters, numbers, and underscores."
      );
      return;
    }

    try {
      setError("");
      const response = await fetch(`${apiUrl}/register`, {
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
      });

      if (response.ok) {
        setSuccess("Registration Successful! Redirecting...");
        const data = await response.json();
        setTimeout(() => {
          login(data.token, data.user_id, data.username, data.isAdmin);
        }, 1000);
      } else {
        const errorData = await response.json();
        setError(errorData.error);
      }
    } catch (error) {
      console.error("Error registering: ", error);
      setError("An error occurred. Please try again.");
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
