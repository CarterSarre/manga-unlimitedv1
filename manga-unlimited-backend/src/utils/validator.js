const validator = require("validator");

// Validation for email
const validateEmail = (email) => {
  return validator.isEmail(email);
};

// Validation for username
const validateUsername = (username) => {
  return /^[a-zA-Z0-9_]{3,15}$/.test(username);
};

// Validation for password
const validatePassword = (password) => {
  return /^[a-zA-Z0-9_]{8,}$/.test(password);
};

// Validation for cover image URL
const validateCoverImageUrl = (url) => {
  return /\.(jpg|jpeg|png)$/i.test(url);
};

// Export all validation functions
module.exports = {
  validateEmail,
  validateUsername,
  validatePassword,
  validateCoverImageUrl,
};
