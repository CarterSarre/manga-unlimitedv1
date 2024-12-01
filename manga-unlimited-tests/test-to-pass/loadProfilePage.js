const { Builder, By, until } = require("selenium-webdriver");
const assert = require("assert");

async function loadProfilePageTest(driver) {
  try {
    await driver.get("http://localhost:5173/login");
    await driver
      .findElement(By.css('input[placeholder="Email or Username"]'))
      .sendKeys("user1");

    await driver
      .findElement(By.css('input[placeholder="Password"]'))
      .sendKeys("user123");

    await driver.findElement(By.css('button[type="submit"]')).click();

    await driver.wait(until.urlIs("http://localhost:5173/"), 10000);

    await driver.get("http://localhost:5173/user/profile");
    await driver.wait(until.elementLocated(By.className("profile-form")), 5000);

    await driver.wait(until.elementLocated(By.css(".profile-stats")), 5000);

    console.log("Load Profile Page Test Passed: Profile page loaded.");
  } catch (error) {
    console.error("Load Profile Page Test Failed:", error.message);
    throw error;
  }
}

module.exports = { loadProfilePageTest };
