const { Builder, By, until } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");

async function loadCreateForumPostTest(driver) {
  try {
    await driver.get("http://localhost:5173/login");

    await driver
      .findElement(By.css('input[placeholder="Email or Username"]'))
      .sendKeys("cartersarre7@gmail.com");

    await driver
      .findElement(By.css('input[placeholder="Password"]'))
      .sendKeys("password");

    await driver.findElement(By.css('button[type="submit"]')).click();

    await driver.wait(until.urlIs("http://localhost:5173/"), 10000);

    await driver.get("http://localhost:5173/forums/new-post");

    await driver.wait(
      until.elementLocated(By.className("add-new-post-wrapper")),
      5000
    );

    console.log(
      "Load Create Forum Post Page test passed: Create forum post page appears."
    );
  } catch (error) {
    console.error(`Load Create Forum Post Page test failed: ${error}`);
    throw error;
  }
}

module.exports = { loadCreateForumPostTest };
