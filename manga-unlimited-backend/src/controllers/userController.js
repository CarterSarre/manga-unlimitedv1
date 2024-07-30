const User = require("../models/user");
const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");

const secret = "your_jwt_secret";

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

    const token = jwt.sign({ userId: newUser.userId }, secret, {
      expiresIn: "1h",
    });

    res
      .status(201)
      .json({ token, userId: newUser.user_id, username: newUser.username });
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

    const token = jwt.sign({ userId: user.user_id }, secret, {
      expiresIn: "1h",
    });

    res.json({ token, userId: user.user_id, username: user.username });
  } catch (error) {
    console.error("Error logging in user: ", error);
    res.status(500).json({ error: "Internal Server Error" });
  }
};

const forgotPassword = async (req, res) => {};

module.exports = {
  register,
  login,
  forgotPassword,
};
