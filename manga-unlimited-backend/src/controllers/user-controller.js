const Sequelize = require("sequelize");
const User = require("../models/user-model");
const Manga = require("../models/manga-model");
const MangaCollection = require("../models/manga-collection-model");
const VolumeCollection = require("../models/volumecollection-model");
const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
const crypto = require("crypto");
const nodemailer = require("nodemailer");
const { Op } = require("sequelize");
const {
  validateEmail,
  validateUsername,
  validatePassword,
} = require("../utils/validator");

const secret = process.env.JWT_SECRET; // Get JWT secret from environment variable

// Create transporter for sending emails
const transporter = nodemailer.createTransport({
  service: "Gmail",
  auth: {
    user: process.env.MAIL_EMAIL,
    pass: process.env.MAIL_PASS,
  },
});

/**
 * Register a new user
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns 201 - Successfully registered user
 * @throws {Error} 500 - Internal Server Error
 */
const register = async (req, res) => {
  const { username, email, password, password_confirm } = req.body;

  try {
    // Check if email is valid
    if (!validateEmail(email)) {
      return res.status(400).json({ error: "Invalid email format." });
    }

    // Check if username is valid
    if (!validateUsername(username)) {
      return res.status(400).json({
        error:
          "Username must be between 3 and 15 characters long and can only contain letters, numbers, and underscores.",
      });
    }

    // Check if a user with the same username or email already exists
    const existingUser = await User.findOne({
      where: {
        [Op.or]: [{ username: username }, { email: email }],
      },
    });

    if (existingUser) {
      if (existingUser.username === username) {
        return res.status(400).json({ error: "Username already exists." });
      }

      if (existingUser.email === email) {
        return res.status(400).json({ error: "Email is already in use." });
      }
    }

    // Check if passwords match
    if (password !== password_confirm) {
      return res.status(400).json({ error: "Passwords do not match." });
    }

    // Check if password is valid
    if (!validatePassword(password)) {
      return res.status(400).json({
        error:
          "Password must be at least 8 characters long and can only contain letters, numbers, and underscores.",
      });
    }

    // Hash password
    const hashedPassword = await bcrypt.hash(password, 10);

    // Create new user
    const newUser = await User.create({
      username,
      email,
      password: hashedPassword,
    });

    // Generate JWT token for the new user
    const token = jwt.sign({ user_id: newUser.user_id }, secret, {
      expiresIn: "1h",
    });

    // Send welcome email to new user
    await transporter.sendMail({
      to: email,
      from: `Manga Unlimited <${process.env.MAIL_EMAIL}>`,
      subject: "Welcome to Manga Unlimited!",
      html: `
      <!DOCTYPE html>
      <html lang="en">
      <head>
          <meta charset="UTF-8">
          <meta name="viewport" content="width=device-width, initial-scale=1.0">
          <style>
              @import url('https://fonts.googleapis.com/css2?family=Roboto:wght@400;700&display=swap');
          </style>
      </head>
      <body style="font-family: 'Roboto', sans-serif; background-color: #f4f4f4; margin: 0; padding: 0; overflow-x: hidden;">
          <div style="width: 100%; background-color: #f4f4f4; padding: 20px;">
              <div style="max-width: 600px; margin: auto; background-color: #ffffff; padding: 20px; border-radius: 8px; box-shadow: 0 4px 8px rgba(0, 0, 0, 0.1);">
                  <p style="color: #555555; font-size: 16px;">Hello ${username},</p>
                  <p style="color: #555555; font-size: 16px;">Thank you for registering with Manga Unlimited! We’re excited to have you join our community of manga enthusiasts.</p>
                  <p style="color: #555555; font-size: 16px;">Here are a few things to get you started:</p>
                  <ul style="color: #555555; font-size: 16px;">
                      <li><a href="${process.env.FRONTEND_URL}/manga/browse" style="color: #444; text-decoration: none;">Browse our manga collection</a></li>
                      <li><a href="${process.env.FRONTEND_URL}/forums" style="color: #444; text-decoration: none;">Join the discussion in our forums</a></li>
                  </ul>
                  <p style="color: #555555; font-size: 16px; margin-top: 20px;">Happy Collecting!</p>
              </div>
          </div>
      </body>
      </html>
    `,
    });

    // Return success message and JWT token
    res.status(201).json({
      token,
      user_id: newUser.user_id,
      username: newUser.username,
      isAdmin: false,
    });
  } catch (error) {
    console.error("Error registering user:", error.message);
    res
      .status(500)
      .json({ error: "An internal server error occurred. Please try again." });
  }
};

/**
 * Login a user
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns 200 - Successfully logged in user
 * @throws {Error} 500 - Internal Server Error
 */
const login = async (req, res) => {
  const { identifier, password } = req.body;

  try {
    // Find user by email or username
    const user = await User.findOne({
      where: {
        [Op.or]: [{ email: identifier }, { username: identifier }],
      },
    });

    // Check if user exists and password is correct
    if (!user || !(await bcrypt.compare(password, user.password))) {
      return res
        .status(401)
        .json({ error: "Invalid email/username or password" });
    }

    // Generate JWT token for the user
    const token = jwt.sign({ user_id: user.user_id }, secret, {
      expiresIn: "1h",
    });

    // Return success message and JWT token
    res.json({
      token,
      user_id: user.user_id,
      username: user.username,
      email: user.email,
      isAdmin: user.isAdmin,
    });
  } catch (error) {
    console.error("Error logging in user: ", error.message);
    res
      .status(500)
      .json({ error: "An internal server error occurred. Please try again." });
  }
};

/**
 * Send a password reset email to a user
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns 200 - Successfully sent password reset email
 * @throws {Error} 500 - Internal Server Error
 */
const forgotPassword = async (req, res) => {
  const { email } = req.body;

  try {
    // Find user by email
    const user = await User.findOne({ where: { email } });

    // Check if user exists
    if (user) {
      const token = crypto.randomBytes(20).toString("hex");
      user.reset_password_token = token;
      user.reset_password_expires = Date.now() + 3600000;
      await user.save();

      const resetURL = `${process.env.FRONTEND_URL}/reset-password/${token}`; // Generate reset URL

      // Send password reset email to user
      await transporter.sendMail({
        to: email,
        from: `Manga Unlimited <${process.env.MAIL_EMAIL}>`,
        subject: "Password Reset Request",
        html: `
        <!DOCTYPE html>
        <html lang="en">
        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <style>
              @import url('https://fonts.googleapis.com/css2?family=Roboto:wght@400;700&display=swap');
            </style>
        </head>
        <body style="font-family: 'Roboto', sans-serif; background-color: #f4f4f4; margin: 0; padding: 0; overflow-x: hidden;">
            <div style="width: 100%; background-color: #f4f4f4; padding: 20px;">
                <div style="max-width: 600px; margin: auto; background-color: #ffffff; padding: 20px; border-radius: 8px; box-shadow: 0 4px 8px rgba(0, 0, 0, 0.1);">
                    <p style="color: #555555; font-size: 16px;">Hello ${user.username},</p>
                    <p style="color: #555555; font-size: 16px;">We received a request to reset your password. Click the button below to reset it.</p>
                    <div style="text-align: center;">
                      <a href="${resetURL}" style="display: inline-block; padding: 15px 25px; font-size: 16px; color: #ffffff; background-color: #444; text-decoration: none; border-radius: 4px; margin-top: 20px; margin-bottom: 20px">Reset Password</a>
                    </div>
                    <p style="color: #555555; font-size: 16px;">Or copy and paste the URL into your browser: </p>
                    <p style="color: #555555; font-size: 16px;">${resetURL}</p>
                    <p style="color: #555555; font-size: 16px;">This password reset link will expire in 60 minutes.</p>
                    <p style="color: #555555; font-size: 16px; margin-top: 20px;">If you didn't request this, please ignore this email.</p>
                </div>
            </div>
        </body>
        </html>
      `,
      });
    }

    // Return success message
    res.status(200).json({
      success:
        "If an account with that email exists, a password reset link has been sent to it.",
    });
  } catch (error) {
    console.error("Error handling forgot password request:", error.message);
    res
      .status(500)
      .json({ error: "An internal server error occurred. Please try again." });
  }
};

/**
 * Reset a user's password
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns 200 - Successfully reset password
 * @throws {Error} 500 - Internal Server Error
 */
const resetPassword = async (req, res) => {
  const { token, password, password_confirm } = req.body;

  try {
    // Check if all required fields are present
    if (!token || !password || !password_confirm) {
      return res.status(400).json({ error: "Missing required field(s)." });
    }

    // Check if passwords match
    if (password !== password_confirm) {
      return res.status(400).json({ error: "Passwords do not match." });
    }

    // Check if password is valid
    if (password.length < 8) {
      return res
        .status(400)
        .json({ error: "Password must be at least 8 characters long." });
    }

    // Find user by reset password token and check if it has expired
    const user = await User.findOne({
      where: {
        reset_password_token: token,
        reset_password_expires: { [Op.gt]: Date.now() },
      },
    });

    // Check if user exists
    if (!user) {
      return res
        .status(400)
        .json({ error: "Password reset token is invalid or has expired." });
    }

    // Check if new password is the same as the current password
    const isSameAsCurrent = await bcrypt.compare(password, user.password);
    if (isSameAsCurrent) {
      return res.status(400).json({
        error: "New password cannot be the same as the current password.",
      });
    }

    // Hash new password and update user
    const hashedPassword = await bcrypt.hash(password, 10);
    user.password = hashedPassword;
    user.reset_password_token = null;
    user.reset_password_expires = null;
    await user.save();

    const loginURL = `${process.env.FRONTEND_URL}/login`;

    // Send password reset confirmation email to user
    await transporter.sendMail({
      to: user.email,
      from: `Manga Unlimited <${process.env.MAIL_EMAIL}>`,
      subject: "Password Reset Confirmation",
      html: `
        <!DOCTYPE html>
        <html lang="en">
        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <style>
              @import url('https://fonts.googleapis.com/css2?family=Roboto:wght@400;700&display=swap');
            </style>
        </head>
        <body style="font-family: 'Roboto', sans-serif; background-color: #f4f4f4; margin: 0; padding: 0; overflow-x: hidden;">
            <div style="width: 100%; background-color: #f4f4f4; padding: 20px;">
                <div style="max-width: 600px; margin: auto; background-color: #ffffff; padding: 20px; border-radius: 8px; box-shadow: 0 4px 8px rgba(0, 0, 0, 0.1);">
                    <p style="color: #555555; font-size: 16px;">Hello ${user.username},</p>
                    <p style="color: #555555; font-size: 16px;">We’re happy to inform you that your password has been successfully reset. You can now log in with your new password.</p>
                    <div style="text-align: center;">
                      <a href="${loginURL}" style="display: inline-block; padding: 15px 25px; font-size: 16px; color: #ffffff; background-color: #444; text-decoration: none; border-radius: 4px; margin-top: 20px; margin-bottom: 20px">Login</a>
                    </div>
                    <p style="color: #555555; font-size: 16px; margin-top: 20px;">Happy Collecting!</p>
                </div>
            </div>
        </body>
        </html>
      `,
    });

    res.status(200).json({ message: "Password has been reset successfully." });
  } catch (error) {
    console.error("Error resetting password:", error.message);
    res
      .status(500)
      .json({ error: "An internal server error occurred. Please try again." });
  }
};

/**
 * Update a user's details
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns 200 - Successfully updated user details
 * @throws {Error} 500 - Internal Server Error
 */
const updateUserDetails = async (req, res) => {
  const { user_id } = req.user;
  const { username, current_password, new_password, password_confirm } =
    req.body;

  try {
    const user = await User.findOne({ where: { user_id } });

    // Check if user exists
    if (!user) {
      return res.status(404).json({ error: "User not found." });
    }

    // Check if username is valid
    if (username && username !== user.username) {
      const usernameExists = await User.findOne({ where: { username } });
      if (usernameExists) {
        return res.status(400).json({ error: "Username is already taken." });
      }
      user.username = username;
    }

    // Check if current password, new password, or password confirmation are present
    if (current_password || new_password || password_confirm) {
      if (!current_password || !new_password || !password_confirm) {
        return res.status(400).json({
          error:
            "Please provide current password, new password, and password confirmation.",
        });
      }

      // Check if current password is correct
      const isPasswordValid = await bcrypt.compare(
        current_password,
        user.password
      );

      // Check if new password and confirmation match
      if (!isPasswordValid) {
        return res
          .status(401)
          .json({ error: "Current password is incorrect." });
      }

      // Check if new password and confirmation match
      if (new_password !== password_confirm) {
        return res
          .status(400)
          .json({ error: "New password and confirmation do not match." });
      }

      // Check if new password is the same as the current password
      const isSameAsCurrent = await bcrypt.compare(new_password, user.password);
      if (isSameAsCurrent) {
        return res.status(400).json({
          error: "New password cannot be the same as the current password.",
        });
      }

      const hashedPassword = await bcrypt.hash(new_password, 10);
      user.password = hashedPassword;
    }

    await user.save();

    res.status(200).json({ success: "User details updated successfully." });
  } catch (error) {
    console.error("Error updating user details:", error.message);
    res.status(500).json({
      error: "An internal server error occurred. Please try again.",
    });
  }
};

/**
 * Get a user's stats
 * @param {Object} req - Request object
 * @param {Object} res - Response object
 * @returns JSON Object of user manga count and volume count
 * @throws {Error} 500 - Internal Server Error
 */
const getUserStats = async (req, res) => {
  const { id } = req.params;

  try {
    const mangaCount = await MangaCollection.count({
      where: {
        user_id: id,
      },
    });

    const volumeCount = await VolumeCollection.count({
      where: {
        user_id: id,
      },
    });

    res.status(200).json({ mangaCount, volumeCount });
  } catch (error) {
    console.error("Error fetching user stats:", error);
    res.status(500).json({ message: "Error fetching user stats" });
  }
};

// Export all functions
module.exports = {
  register,
  login,
  forgotPassword,
  resetPassword,
  updateUserDetails,
  getUserStats,
};
