const { Builder, By, until } = require("selenium-webdriver");
const assert = require("assert");

async function deleteForumPostTest(driver) {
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

    await driver.get("http://localhost:5173/forums/new-post");

    await driver
      .findElement(By.css('input[name="title"]'))
      .sendKeys("Test Forum Post" + Date.now());
    await driver
      .findElement(By.css('textarea[name="description"]'))
      .sendKeys("This is a test description for the forum post.");

    await driver.findElement(By.css('button[type="submit"]')).click();

    await driver.wait(until.elementLocated(By.css(".success")), 10000);

    await driver.wait(until.elementLocated(By.className("trash-icon")), 10000);

    await driver.findElement(By.className("trash-icon")).click();

    await driver.findElement(By.className("delete")).click();

    await driver.wait(until.elementLocated(By.css(".success")), 10000);

    let successMessage = await driver.findElement(By.css(".success"));
    assert.strictEqual(
      await successMessage.getText(),
      "Forum post deleted successfully",
      "Failed to delete forum post successfully."
    );

    console.log("Delete forum post test passed: Forum post deleted.");
  } catch (error) {
    console.error("Delete forum post test failed:", error);
    throw error;
  }
}

module.exports = { deleteForumPostTest };
