const { Builder, By, until } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");

async function loadForumPageTest(driver) {
  try {
    await driver.get("http://localhost:5173/forums");

    await driver.wait(until.elementLocated(By.className("forum-posts")), 5000);

    await driver.wait(until.elementLocated(By.className("forum-post")), 5000);

    console.log(
      "Load Forums Page test passed: Forum posts appear on forums page."
    );
  } catch (error) {
    console.error(`Load Forums Page test failed: ${error}`);
    throw error;
  }
}

module.exports = { loadForumPageTest };
