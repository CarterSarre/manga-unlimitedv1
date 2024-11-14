const { Builder, By, until } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");

async function searchManageBrowseTest(driver) {
  try {
    await driver.get("http://localhost:5173/manga/browse");

    await driver.findElement(By.name("title")).sendKeys("One Piece");

    await driver.wait(until.elementLocated(By.className("manga-item")), 5000);

    let mangaItems = await driver.findElements(By.className("manga-item"));
    let firstMangaTitle = await mangaItems[0].getText();
    if (firstMangaTitle.includes("One Piece")) {
      console.log("Search Manga test passed: One Piece found.");
    } else {
      console.error("Search Manga test failed: One Piece not found.");
    }
  } catch (error) {
    console.error(`Search Manga Browse test failed: ${error}`);
  }
}

module.exports = { searchManageBrowseTest };
