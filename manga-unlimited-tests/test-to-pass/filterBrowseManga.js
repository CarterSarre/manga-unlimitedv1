const { Builder, By, until } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");

async function filterBrowseManga(driver) {
  try {
    await driver.get("http://localhost:5173/manga/browse");

    await driver.findElement(By.name("genre")).sendKeys("Action");

    await driver.wait(until.elementLocated(By.className("manga-item")), 5000);

    let mangaItems = await driver.findElements(By.className("manga-item"));
    if (mangaItems.length > 0) {
      console.log("Browse Filter test passed: Action manga found.");
    } else {
      console.error("Browse Filter test failed: Action manga not found.");
    }
  } catch (error) {
    console.error(`Filter Browse Manga test failed: ${error}`);
    throw error;
  }
}

module.exports = { filterBrowseManga };
