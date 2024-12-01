const { Builder, By, until } = require("selenium-webdriver");
const assert = require("assert");

async function loadEditFeaturedMangaTest(driver) {
  try {
    await driver.get("http://localhost:5173/login");
    await driver
      .findElement(By.css('input[placeholder="Email or Username"]'))
      .sendKeys("admin1");

    await driver
      .findElement(By.css('input[placeholder="Password"]'))
      .sendKeys("admin123");

    await driver.findElement(By.css('button[type="submit"]')).click();

    await driver.wait(until.urlIs("http://localhost:5173/"), 10000);

    await driver.get("http://localhost:5173/admin/manga/featured/edit");
    await driver.wait(
      until.elementLocated(By.css(".edit-featured-grid")),
      5000
    );

    await driver.wait(until.elementLocated(By.css(".manga-input-box")), 5000);

    console.log(
      "Load Edit Featured Manga Test Passed: Edit featured manga page loaded."
    );
  } catch (error) {
    console.error("Load Edit Featured Manga Test Failed:", error.message);
    throw error;
  }
}

module.exports = { loadEditFeaturedMangaTest };
