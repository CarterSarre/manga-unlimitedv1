export const validateEmail = (email) => {
  const re = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  return re.test(String(email).toLowerCase());
};

export const validateUsername = (username) => {
  return /^[a-zA-Z0-9_]{3,15}$/.test(username);
};

export const validatePassword = (password) => {
  return /^[a-zA-Z0-9_]{8,}$/.test(password);
};

export const validatePasswordMatch = (password, passwordConfirm) => {
  return password === passwordConfirm;
};

export const validateCoverImageUrl = (url) => {
  return /\.(jpg|jpeg|png)$/i.test(url);
};
