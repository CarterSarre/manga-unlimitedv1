const { Builder, By, until } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");

async function loadBrowsePageTest(driver) {
  try {
    await driver.get("http://localhost:5173/manga/browse");

    await driver.wait(until.elementLocated(By.className("manga-grid")), 5000);

    await driver.wait(until.elementLocated(By.className("manga-item")), 5000);

    console.log("Load Browse Page test passed: Manga appears on browse page.");
  } catch (error) {
    console.error(`Load Browse Page test failed: ${error}`);
    throw error;
  }
}

module.exports = { loadBrowsePageTest };
