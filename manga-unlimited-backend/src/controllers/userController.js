const User = require("../models/user");
const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
const crypto = require("crypto");
const nodemailer = require("nodemailer");
const { Op } = require("sequelize");

const secret = "your_jwt_secret";

const transporter = nodemailer.createTransport({
  service: "Gmail",
  auth: {
    user: process.env.MAIL_EMAIL,
    pass: process.env.MAIL_PASS,
  },
});

const register = async (req, res) => {
  const { username, email, password, password_confirm } = req.body;

  try {
    const existingUsername = await User.findOne({
      where: { username: username },
    });
    const existingEmail = await User.findOne({ where: { email: email } });

    if (existingUsername) {
      return res.status(400).json({ error: "Username already exists." });
    }

    if (existingEmail) {
      return res.status(400).json({ error: "Email is already in use." });
    }

    if (password !== password_confirm) {
      return res.status(400).json({ error: "Passwords do not match." });
    }

    const hashedPassword = await bcrypt.hash(password, 10);
    const newUser = await User.create({
      username: username,
      email: email,
      password: hashedPassword,
    });

    const token = jwt.sign({ user_id: newUser.user_id }, secret, {
      expiresIn: "1h",
    });

    res
      .status(201)
      .json({ token, user_id: newUser.user_id, username: newUser.username });
  } catch (error) {
    console.error("Error registering user:", error);
    res.status(500).json({ error: "Internal Server Error" });
  }
};

const login = async (req, res) => {
  const { email, password } = req.body;

  try {
    const user = await User.findOne({ where: { email } });

    if (!user || !(await bcrypt.compare(password, user.password))) {
      return res.status(401).json({ error: "Invalid email or password" });
    }

    const token = jwt.sign({ user_id: user.user_id }, secret, {
      expiresIn: "1h",
    });

    res.json({ token, user_id: user.user_id, username: user.username });
  } catch (error) {
    console.error("Error logging in user: ", error);
    res.status(500).json({ error: "Internal Server Error" });
  }
};

const forgotPassword = async (req, res) => {
  const { email } = req.body;

  try {
    const user = await User.findOne({ where: { email } });
    if (!user) {
      return res
        .status(400)
        .json({ error: "No account with that email address." });
    }

    const token = crypto.randomBytes(20).toString("hex");
    user.reset_password_token = token;
    user.reset_password_expires = Date.now() + 3600000;
    await user.save();

    const resetURL = `http://localhost:5173/reset-password/${token}`;
    await transporter.sendMail({
      from: "no-reply@example.com",
      to: email,
      subject: "Manga Unlimited Password Reset",
      text: `You are receiving this because you (or someone else) have requested the reset of the password for your account.\n\n
        Please click on the following link, or paste this into your browser to complete the process:\n\n
        ${resetURL}\n\n
        If you did not request this, please ignore this email and your password will remain unchanged.\n`,
    });

    res
      .status(200)
      .json({ message: "Password reset link has been sent to your email." });
  } catch (error) {
    console.error("Error handling forgot password request:", error);
    res.status(500).json({ error: "An error occurred. Please try again." });
  }
};

const resetPassword = async (req, res) => {
  const { token, password } = req.body;

  try {
    const user = await User.findOne({
      where: {
        reset_password_token: token,
        reset_password_expires: { [Op.gt]: Date.now() },
      },
    });

    if (!user) {
      return res
        .status(400)
        .json({ error: "Password reset token is invalid or has expired." });
    }

    const hashedPassword = await bcrypt.hash(password, 10);
    user.password = hashedPassword;
    user.reset_password_token = null;
    user.reset_password_expires = null;
    await user.save();

    res.status(200).json({ message: "Password has been reset successfully." });
  } catch (error) {
    console.error("Error resetting password:", error);
    res.status(500).json({ error: "An error occurred. Please try again." });
  }
};

module.exports = {
  register,
  login,
  forgotPassword,
  resetPassword,
};
