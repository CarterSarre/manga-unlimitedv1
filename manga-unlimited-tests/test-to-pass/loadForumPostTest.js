const { Builder, By, until } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");

async function loadForumPostTest(driver) {
  try {
    await driver.get("http://localhost:5173/forums/186");

    await driver.wait(
      until.elementLocated(By.className("forum-post-item")),
      5000
    );

    await driver.wait(until.elementLocated(By.className("post-header")), 5000);

    await driver.wait(until.elementLocated(By.className("post-body")), 5000);

    console.log(
      "Load Forum Post test passed: Forum post appears on post page."
    );
  } catch (error) {
    console.error(`Load Forum Post Page test failed: ${error}`);
    throw error;
  }
}

module.exports = { loadForumPostTest };
