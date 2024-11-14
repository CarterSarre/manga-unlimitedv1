const { Builder, By, until } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");

async function loadCollectionPageTest(driver) {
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

    await driver.get("http://localhost:5173/user/collection");

    await driver.wait(until.elementLocated(By.className("manga-grid")), 5000);

    await driver.wait(until.elementLocated(By.className("manga-item")), 5000);

    console.log(
      "Load Collection Page test passed: Collected Manga appears on collection page."
    );
  } catch (error) {
    console.error(`Load Collection Page test failed: ${error}`);
    throw error;
  }
}

module.exports = { loadCollectionPageTest };
