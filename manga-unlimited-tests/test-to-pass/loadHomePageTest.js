const { Builder, By, until } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");

(async function loadHomePageTest() {
  let driver = await new Builder()
    .forBrowser("chrome")
    .setChromeOptions(new chrome.Options())
    .build();

  try {
    await driver.get("http://localhost:5173/");

    await driver.wait(
      until.elementLocated(By.className("featured-manga-grid")),
      5000
    );

    await driver.wait(
      until.elementLocated(By.className("featured-manga-item")),
      5000
    );

    console.log(
      "Load Home Page test passed: Featured manga appears on homepage."
    );
  } catch (error) {
    console.error(`Test failed: ${error}`);
  } finally {
    await driver.quit();
  }
})();
