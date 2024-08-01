const validator = require("validator");

const validateEmail = (email) => {
  return validator.isEmail(email);
};

const validateUsername = (username) => {
  return /^[a-zA-Z0-9_]+$/.test(username);
};

module.exports = {
  validateEmail,
  validateUsername,
};
