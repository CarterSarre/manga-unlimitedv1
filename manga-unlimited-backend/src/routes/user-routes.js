const express = require("express");
const router = express.Router();
const authenticator = require("../utils/authenticator");
const userController = require("../controllers/user-controller");

// Routes for user
router.post("/register", userController.register);
router.post("/login", userController.login);
router.post("/forgot-password", userController.forgotPassword);
router.post("/reset-password", userController.resetPassword);
router.get("/stats/:id", userController.getUserStats);
router.put(
  "/update-user-details",
  authenticator,
  userController.updateUserDetails
);

module.exports = router;
