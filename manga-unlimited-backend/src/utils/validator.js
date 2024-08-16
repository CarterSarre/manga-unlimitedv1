const validator = require("validator");

const validateEmail = (email) => {
  return validator.isEmail(email);
};

const validateUsername = (username) => {
  return /^[a-zA-Z0-9_]{3,15}$/.test(username);
};

const validatePassword = (password) => {
  return /^[a-zA-Z0-9_]{8,}$/.test(password);
};

const validateCoverImageUrl = (url) => {
  return /\.(jpg|jpeg|png)$/i.test(url);
};

module.exports = {
  validateEmail,
  validateUsername,
  validatePassword,
  validateCoverImageUrl,
};
