import React, { useState, useEffect } from "react";
import { FaUser } from "react-icons/fa";
import { Link } from "react-router-dom";
import { validateEmail } from "../../utils/validator";
import "./Authentication.css";
import { fetchData } from "../../utils/apiUtils";

/**
 * Forgot Password Component
 * @returns {JSX.Element} Forgot Password Component
 */
const ForgotPassword = () => {
  const apiUrl = import.meta.env.VITE_API_KEY; // Get API URL from environment variable
  const [email, setEmail] = useState(""); // State for email input
  const [isButtonDisabled, setIsButtonDisabled] = useState(true); // State for button disabled state
  const [loading, setLoading] = useState(false); // State for loading state
  const [success, setSuccess] = useState(""); // State for success message
  const [error, setError] = useState(""); // State for error message

  // Validate email input
  useEffect(() => {
    setIsButtonDisabled(!validateEmail(email));
  }, [email]);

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
        body: JSON.stringify({ email }),
      };

      const data = await fetchData(`${apiUrl}/forgot-password`, options);

      setIsButtonDisabled(true);
      setSuccess(data.success);
    } catch (error) {
      console.error("Error sending password reset email:", error);
      setError(error.message || "An error occurred. Please try again.");
      setSuccess("");
    } finally {
      setLoading(false);
    }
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
