import React, { useState, useEffect } from "react";
import { useParams, useNavigate } from "react-router-dom";
import { FaLock, FaEye, FaEyeSlash } from "react-icons/fa";
import { validatePasswordMatch } from "../../utils/validator";
import "./Authentication.css";
import { fetchData } from "../../utils/apiUtils";

/**
 * Reset Password Component
 * @returns {JSX.Element} Reset Password Component
 */
const ResetPassword = () => {
  const apiUrl = import.meta.env.VITE_API_KEY; // Get API URL from environment variable
  const { token } = useParams(); // Get token from URL params
  const navigate = useNavigate(); // Use navigate hook from react-router-dom
  const [password, setPassword] = useState(""); // State for password input
  const [passwordConfirm, setPasswordConfirm] = useState(""); // State for password confirmation input
  const [showPassword, setShowPassword] = useState(false); // State for password visibility
  const [showPasswordConfirm, setShowPasswordConfirm] = useState(false); // State for password confirmation visibility
  const [isButtonDisabled, setIsButtonDisabled] = useState(true); // State for button disabled state
  const [loading, setLoading] = useState(false); // State for loading state
  const [error, setError] = useState(""); // State for error message
  const [success, setSuccess] = useState(""); // State for success message

  // Validate form inputs
  useEffect(() => {
    const isFormValid = password && passwordConfirm;
    setIsButtonDisabled(!isFormValid);
  }, [password, passwordConfirm]);

  // Redirect to login page if success message is present
  useEffect(() => {
    if (success) {
      const timer = setTimeout(() => {
        navigate("/login");
      }, 2000);

      return () => clearTimeout(timer);
    }
  }, [success, navigate]);

  // Handle form submission
  const handleSubmit = async (event) => {
    event.preventDefault();
    setLoading(true);

    // Validate password confirmation
    if (!validatePasswordMatch(password, passwordConfirm)) {
      setError("Passwords do not match.");
      setLoading(false);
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
          token,
          password,
          password_confirm: passwordConfirm,
        }),
      };

      await fetchData(`${apiUrl}/reset-password`, options);

      setIsButtonDisabled(true);
      setSuccess("Password has been reset successfully.");
    } catch (error) {
      console.error("Error resetting password:", error);
      setError(error.message || "An error occurred. Please try again.");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="reset-password-wrapper">
      <form onSubmit={handleSubmit}>
        <h1>Reset Password</h1>

        <div className="input-box">
          <input
            type={showPassword ? "text" : "password"}
            placeholder="New Password"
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
            placeholder="Confirm New Password"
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

        <button type="submit" disabled={isButtonDisabled || loading}>
          {loading ? "Loading..." : "Reset Password"}
        </button>
      </form>
    </div>
  );
};

export default ResetPassword;
