const { Builder, By, until } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");

async function browsePaginationTest(driver) {
  try {
    await driver.get("http://localhost:5173/manga/browse");

    await driver.findElement(By.className("pagination-button-right")).click();

    await driver.wait(until.elementLocated(By.className("manga-item")), 5000);

    let page = await driver.findElement(By.className("active")).getText();
    if (page === "2") {
      console.log("Browse Pagination test passed: Page 2 found.");
    } else {
      console.error("Browse Pagination test failed: Page 2 not found.");
    }
  } catch (error) {
    console.error(`Browse Pagination test failed: ${error}`);
    throw error;
  }
}

module.exports = { browsePaginationTest };
