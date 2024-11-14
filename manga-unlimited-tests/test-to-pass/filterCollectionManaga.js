const { Builder, By, until } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");

async function filterCollectionManga(driver) {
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

    await driver.findElement(By.name("genre")).sendKeys("Action");

    await driver.wait(until.elementLocated(By.className("manga-item")), 5000);

    let mangaItems = await driver.findElements(By.className("manga-item"));
    if (mangaItems.length > 0) {
      console.log("Filter Collection Manga test passed: Action manga found.");
    } else {
      console.error(
        "Filter Collection Manga test failed: Action manga not found."
      );
    }
  } catch (error) {
    console.error(`Filter Collection Manga test failed: ${error}`);
    throw error;
  }
}

module.exports = { filterCollectionManga };
