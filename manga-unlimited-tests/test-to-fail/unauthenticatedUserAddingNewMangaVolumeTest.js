const { Builder, By, until } = require("selenium-webdriver");
const assert = require("assert");

async function unauthenticatedUserAddingNewMangaVolumeTest(driver) {
  try {
    await driver.get("http://localhost:5173/admin/manga/new");

    await driver.wait(until.urlIs("http://localhost:5173/login"), 10000);

    let currentUrl = await driver.getCurrentUrl();
    assert.strictEqual(currentUrl, "http://localhost:5173/login");

    await driver.get("http://localhost:5173/admin/volume/new");

    await driver.wait(until.urlIs("http://localhost:5173/login"), 10000);

    currentUrl = await driver.getCurrentUrl();
    assert.strictEqual(currentUrl, "http://localhost:5173/login");

    console.log(
      "Unauthenticated user adding new manga and volume test passed: Redirected to login page when not logged in."
    );
  } catch (error) {
    console.error(
      "Unauthenticated user adding new manga and molume test failed: ",
      error
    );
    throw error;
  }
}

module.exports = { unauthenticatedUserAddingNewMangaVolumeTest };
