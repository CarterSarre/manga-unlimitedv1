import React, { useState } from "react";
import { FaUser } from "react-icons/fa";
import "../styles/authentication.css";

const ForgotPassword = () => {
  const apiUrl = import.meta.env.VITE_API_KEY;
  const [email, setEmail] = useState("");
  const [success, setSuccess] = useState("");
  const [error, setError] = useState("");

  const handleSubmit = async (event) => {
    event.preventDefault();

    try {
      setError("");
      const response = await fetch(`${apiUrl}/api/forgot-password`, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({ email }),
      });

      if (response.ok) {
        setSuccess("Password reset link has been sent to your email.");
      } else {
        const errorData = await response.json();
        setError(errorData.error);
        setSuccess("");
      }
    } catch (error) {
      console.error("Error sending password reset email:", error);
      setError("An error occurred. Please try again.");
      setSuccess("");
    }
  };

  const validateEmail = (email) => {
    const re = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    return re.test(String(email).toLowerCase());
  };

  return (
    <div className="forgot-password-wrapper">
      <form onSubmit={handleSubmit}>
        <h1>Forgot Password</h1>

        <div className="input-box">
          <input
            type="email"
            placeholder="Enter your email"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            required
          />
          <FaUser className="icon" />
        </div>

        {success && <p className="success">{success}</p>}

        {error && <p className="error">{error}</p>}

        <button type="submit" disabled={!validateEmail(email)}>
          Send Reset Link
        </button>

        <div className="login">
          <a href="/login">Back to login</a>
        </div>
      </form>
    </div>
  );
};

export default ForgotPassword;
