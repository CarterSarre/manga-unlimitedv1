// Validate email
export const validateEmail = (email) => {
  const re = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  return re.test(String(email).toLowerCase());
};

// Validate username
export const validateUsername = (username) => {
  return /^[a-zA-Z0-9_]{3,15}$/.test(username);
};

// Validate password
export const validatePassword = (password) => {
  return /^[a-zA-Z0-9_]{8,}$/.test(password);
};

// Validate password match
export const validatePasswordMatch = (password, passwordConfirm) => {
  return password === passwordConfirm;
};

// Validate cover image URL
export const validateCoverImageUrl = (url) => {
  return /\.(jpg|jpeg|png)$/i.test(url);
};
