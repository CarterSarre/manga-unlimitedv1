const { Builder, By, until } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");
const assert = require("assert");

(async function searchbarTest() {
  let driver = await new Builder()
    .forBrowser("chrome")
    .setChromeOptions(new chrome.Options())
    .build();

  try {
    await driver.get("http://localhost:5173/");

    const searchBar = await driver.wait(
      until.elementLocated(By.css('input[placeholder="Search"]')),
      5000
    );

    const searchQuery = "Naruto";
    await searchBar.sendKeys(searchQuery);

    await driver.wait(until.elementLocated(By.css(".search-dropdown")), 5000);

    const results = await driver.findElements(
      By.css(".search-dropdown .search-result-item")
    );

    assert(results.length > 0, "No search results found!");

    const resultTexts = await Promise.all(
      results.map((result) => result.getText())
    );
    assert(
      resultTexts.some((text) => text.includes(searchQuery)),
      "Search results do not include the query!"
    );

    console.log(
      "Searchbar test passed: Searchbar dynamically displays results as user types."
    );
  } catch (error) {
    console.error("Searchbar test failed:", error);
  } finally {
    await driver.quit();
  }
})();
