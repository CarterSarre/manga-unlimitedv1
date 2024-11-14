const { Builder, By, until } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");

async function searchMangaCollectionTest(driver) {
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

    await driver.findElement(By.name("title")).sendKeys("Death Note");

    await driver.wait(until.elementLocated(By.className("manga-item")), 5000);

    let mangaItems = await driver.findElements(By.className("manga-item"));
    let firstMangaTitle = await mangaItems[0].getText();
    if (firstMangaTitle.includes("Death Note")) {
      console.log("Search Manga Collection test passed: Death Note found.");
    } else {
      console.error(
        "Search Manga Collection test failed: Death Note not found."
      );
    }
  } catch (error) {
    console.error(`Search Manga Collection test failed: ${error}`);
  }
}

module.exports = { searchMangaCollectionTest };
