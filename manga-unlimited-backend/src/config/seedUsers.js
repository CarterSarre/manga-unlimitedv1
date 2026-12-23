const bcrypt = require("bcryptjs");
const sequelize = require("./database");
const User = require("../models/user-model");
require("dotenv").config();

async function seedUsers() {
  try {
    await sequelize.sync();

    const users = [
      {
        username: process.env.ADMIN_USERNAME,
        email: process.env.ADMIN_EMAIL,
        password: process.env.ADMIN_PASSWORD,
        isAdmin: true,
      },
      {
        username: process.env.USER_USERNAME,
        email: process.env.USER_EMAIL,
        password: process.env.USER_PASSWORD,
        isAdmin: false,
      },
    ];

    for (const user of users) {
      const hashedPassword = await bcrypt.hash(user.password, 10);
      await User.create({
        username: user.username,
        email: user.email,
        password: hashedPassword,
        isAdmin: user.isAdmin,
      });
    }

    console.log("Users inserted.");
  } catch (error) {
    console.error("Error seeding users:", error);
  } finally {
    await sequelize.close();
  }
}

seedUsers();
