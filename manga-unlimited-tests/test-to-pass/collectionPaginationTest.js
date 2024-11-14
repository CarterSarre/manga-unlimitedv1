const { Builder, By, until } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");

async function collectionPaginationTest(driver) {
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

    await driver.wait(
      until.elementLocated(By.className("pagination-button-right")),
      5000
    );
    await driver.findElement(By.className("pagination-button-right")).click();

    await driver.wait(until.elementLocated(By.className("manga-item")), 5000);

    let page = await driver.findElement(By.className("active")).getText();
    if (page === "2") {
      console.log("Collection Pagination test passed: Page 2 found.");
    } else {
      console.error("Collection Pagination test failed: Page 2 not found.");
    }
  } catch (error) {
    console.error(`Collection Pagination test failed: ${error}`);
    throw error;
  }
}

module.exports = { collectionPaginationTest };
