import React, { useState, useEffect, useRef } from "react";
import { fetchData } from "../../utils/apiUtils";
import { useAuth } from "../../authContext";
import { Link } from "react-router-dom";
import "./Profile.css";
import CircularProgress from "@mui/material/CircularProgress";

/**
 * Profile Component
 * @returns {JSX.Element} Profile Component
 */
const Profile = () => {
  const apiUrl = import.meta.env.VITE_API_KEY; // Get API URL from environment variable
  const [userStats, setUserStats] = useState(null); // State for user stats
  const { user, updateUser } = useAuth(); // Get user from auth context
  const [username, setUsername] = useState(user.username); // State for username
  const [isChangingPassword, setIsChangingPassword] = useState(false); // State for changing password
  const [currentPassword, setCurrentPassword] = useState(""); // State for current password
  const [newPassword, setNewPassword] = useState(""); // State for new password
  const [passwordConfirm, setPasswordConfirm] = useState(""); // State for password confirm
  const [error, setError] = useState(null); // State for error message
  const [success, setSuccess] = useState(null); // State for success message
  const [loading, setLoading] = useState(true); // State for loading

  // Fetch user stats
  useEffect(() => {
    const fetchUserStats = async () => {
      try {
        const userStats = await fetchData(`${apiUrl}/stats/${user.user_id}`);
        setUserStats(userStats);
      } catch (error) {
        console.error("Error fetching user stats:", error);
      } finally {
        setLoading(false);
      }
    };

    fetchUserStats();
  }, [user.user_id]);

  // Handle form submission
  const handleFormSubmit = async (e) => {
    e.preventDefault();
    setError(null);

    const options = {
      method: "PUT",
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${localStorage.getItem("token")}`,
      },
      body: JSON.stringify({
        username,
        current_password: currentPassword,
        new_password: newPassword,
        password_confirm: passwordConfirm,
      }),
    };

    try {
      await fetchData(`${apiUrl}/update-user-details`, options);
      updateUser({ ...user, username });
      setSuccess("User details updated successfully");
      setIsChangingPassword(false);
      setCurrentPassword("");
      setNewPassword("");
      setPasswordConfirm("");
      setTimeout(() => {
        setSuccess(null);
      }, 2000);
    } catch (error) {
      console.error("Error updating collection:", error);
      setError(error.message || "Failed to update collection.");
    }
  };

  // Handle toggling password change form
  const handleToggleChangePassword = () => {
    if (isChangingPassword) {
      setCurrentPassword("");
      setNewPassword("");
      setPasswordConfirm("");
    }

    setIsChangingPassword(!isChangingPassword);
  };

  return loading ? (
    <CircularProgress />
  ) : (
    <div className="profile-wrapper">
      <div className="profile-details">
        <h2 className="">Profile</h2>
        {user?.isAdmin && <h3 className="admin-badge">Admin</h3>}

        <form className="profile-form" onSubmit={handleFormSubmit}>
          <label>Email:</label>
          <input type="email" value={user.email} readOnly />

          <div>
            <label>Username:</label>
            <input
              type="text"
              value={username}
              name="username"
              onChange={(e) => setUsername(e.target.value)}
            />
          </div>

          <button type="button" onClick={handleToggleChangePassword}>
            Change Password
          </button>

          {isChangingPassword && (
            <>
              <div>
                <label>Current Password:</label>
                <input
                  type="password"
                  name="current_password"
                  value={currentPassword}
                  onChange={(e) => setCurrentPassword(e.target.value)}
                />
              </div>
              <div>
                <label>New Password:</label>
                <input
                  type="password"
                  name="new_password"
                  value={newPassword}
                  onChange={(e) => setNewPassword(e.target.value)}
                />
              </div>
              <div>
                <label>Confirm New Password:</label>
                <input
                  type="password"
                  name="password_confirm"
                  value={passwordConfirm}
                  onChange={(e) => setPasswordConfirm(e.target.value)}
                />
              </div>
            </>
          )}

          {error && <p className="error">{error}</p>}

          {success && <p className="success">{success}</p>}

          <button type="submit" className="update-button">
            Update Profile
          </button>
        </form>
      </div>

      {userStats && (
        <div className="profile-stats">
          <h3>Profile Stats:</h3>
          <p>Total Manga Collected: {userStats.mangaCount}</p>
          <p>Total Volumes Collected: {userStats.volumeCount}</p>
          {user?.isAdmin && (
            <div className="admin-tools">
              <h3>Admin Tools</h3>
              <Link to={"/admin/manga/featured/edit"}>
                Edit Weekly Featured Manga
              </Link>
              <Link to={"/admin/manga/new"}>Add Manga</Link>
              <Link to={"/admin/volume/new"}>Add Volume</Link>
            </div>
          )}
        </div>
      )}
    </div>
  );
};

export default Profile;
