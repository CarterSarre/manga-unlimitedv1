import React, { useState } from "react";
import { FaUser } from "react-icons/fa";
import { Link } from "react-router-dom";
import "./Authentication.css";

const ForgotPassword = () => {
  const apiUrl = import.meta.env.VITE_API_KEY;
  const [email, setEmail] = useState("");
  const [isButtonDisabled, setIsButtonDisabled] = useState(true);
  const [loading, setLoading] = useState(false);
  const [success, setSuccess] = useState("");
  const [error, setError] = useState("");

  const handleSubmit = async (event) => {
    event.preventDefault();
    setLoading(true);

    try {
      setError("");
      const response = await fetch(`${apiUrl}/forgot-password`, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({ email }),
      });

      if (response.ok) {
        setIsButtonDisabled(true);
        const data = await response.json();
        setSuccess(data.success);
      } else {
        const errorData = await response.json();
        setError(errorData.error);
        setSuccess("");
      }
    } catch (error) {
      console.error("Error sending password reset email:", error);
      setError("An error occurred. Please try again.");
      setSuccess("");
    } finally {
      setLoading(false);
    }
  };

  const validateEmail = (email) => {
    const re = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    setIsButtonDisabled(!re.test(String(email).toLowerCase()));
  };

  return (
    <div className="forgot-password-wrapper">
      <form onSubmit={handleSubmit}>
        <h1>Forgot Password</h1>

        <p>
          Please enter your email address below and we'll send you a link to
          reset your password.
        </p>

        <div className="input-box">
          <input
            type="email"
            placeholder="Email"
            value={email}
            onChange={(e) => {
              setEmail(e.target.value);
              validateEmail(e.target.value);
            }}
            required
            disabled={loading}
          />
          <FaUser className="icon" />
        </div>

        {success && <p className="success">{success}</p>}

        {error && <p className="error">{error}</p>}

        <button type="submit" disabled={isButtonDisabled || loading}>
          {loading ? "Loading..." : "Send Reset Link"}
        </button>

        <div className="login">
          <Link to="/login">Back to login</Link>
        </div>
      </form>
    </div>
  );
};

export default ForgotPassword;
