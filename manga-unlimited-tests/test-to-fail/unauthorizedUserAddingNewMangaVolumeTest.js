const { Builder, By, until } = require("selenium-webdriver");
const assert = require("assert");

async function unathorizedUserAddingNewMangaVolumeTest(driver) {
  try {
    await driver.get("http://localhost:5173/login");

    await driver
      .findElement(By.css('input[placeholder="Email or Username"]'))
      .sendKeys("cartersarre728@gmail.com");

    await driver
      .findElement(By.css('input[placeholder="Password"]'))
      .sendKeys("password");

    await driver.findElement(By.css('button[type="submit"]')).click();

    await driver.wait(until.urlIs("http://localhost:5173/"), 10000);

    await driver.get("http://localhost:5173/admin/manga/new");

    await driver.wait(
      until.urlIs("http://localhost:5173/not-authorized"),
      10000
    );

    let currentUrl = await driver.getCurrentUrl();
    assert.strictEqual(currentUrl, "http://localhost:5173/not-authorized");

    await driver.get("http://localhost:5173/admin/volume/new");

    await driver.wait(
      until.urlIs("http://localhost:5173/not-authorized"),
      10000
    );

    currentUrl = await driver.getCurrentUrl();
    assert.strictEqual(currentUrl, "http://localhost:5173/not-authorized");

    console.log(
      "Unauthorized user adding new manga and volume test passed: Redirected to unauthorized page when not admin."
    );
  } catch (error) {
    console.error(
      "Unauthorized user adding new manga and volume test failed: ",
      error
    );
    throw error;
  }
}

module.exports = { unathorizedUserAddingNewMangaVolumeTest };
