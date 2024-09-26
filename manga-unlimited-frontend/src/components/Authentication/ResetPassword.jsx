import React, { useState, useEffect } from "react";
import { useParams, useNavigate } from "react-router-dom";
import { FaLock, FaEye, FaEyeSlash } from "react-icons/fa";
import { validatePasswordMatch } from "../../utils/validator";
import "./Authentication.css";
import { fetchData } from "../../utils/apiUtils";

const ResetPassword = () => {
  const apiUrl = import.meta.env.VITE_API_KEY;
  const { token } = useParams();
  const navigate = useNavigate();
  const [password, setPassword] = useState("");
  const [passwordConfirm, setPasswordConfirm] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [showPasswordConfirm, setShowPasswordConfirm] = useState(false);
  const [isButtonDisabled, setIsButtonDisabled] = useState(true);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");
  const [success, setSuccess] = useState("");

  useEffect(() => {
    const isFormValid = password && passwordConfirm;
    setIsButtonDisabled(!isFormValid);
  }, [password, passwordConfirm]);

  useEffect(() => {
    if (success) {
      const timer = setTimeout(() => {
        navigate("/login");
      }, 2000);

      return () => clearTimeout(timer);
    }
  }, [success, navigate]);

  const handleSubmit = async (event) => {
    event.preventDefault();
    setLoading(true);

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

        <button type="submit" disabled={isButtonDisabled || loading}>
          {loading ? "Loading..." : "Reset Password"}
        </button>
      </form>
    </div>
  );
};

export default ResetPassword;
