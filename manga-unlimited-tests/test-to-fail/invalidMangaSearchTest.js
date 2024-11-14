const { Builder, By, until } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");

async function invalidManagaSearchTest(driver) {
  try {
    await driver.get("http://localhost:5173/manga/browse");

    await driver.findElement(By.name("title")).sendKeys("Invalid Title");

    let noMangaMessage = await driver.findElements(
      By.className("no-manga-message")
    );

    if (noMangaMessage.length > 0) {
      let messageText = await noMangaMessage[0].getText();
      if (messageText === "No manga match your filters.") {
        console.log(
          "Invalid Manga Search test passed: No manga message is displayed as expected."
        );
      } else {
        console.error(
          "Invalid Manga Search test failed: The message text is incorrect."
        );
      }
    } else {
      console.error(
        "Invalid Manga Search test failed: 'No manga match your filters' message is not displayed."
      );
    }
  } catch (error) {
    console.error(`Invalid Manga Search test failed: ${error}`);
    throw error;
  }
}

module.exports = { invalidManagaSearchTest };
