const { Builder, By, until } = require("selenium-webdriver");
const assert = require("assert");

async function forumPostFailureTest(driver) {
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

    await driver.findElement(By.css('button[type="submit"]')).click();

    let errorMessage = await driver.findElement(By.css(".error"), 10000);
    assert.strictEqual(
      await errorMessage.getText(),
      "Please fill in all required fields.",
      "Expected error message not found."
    );

    await driver.findElement(By.css('input[name="title"]')).sendKeys("Test");

    await driver.findElement(By.css('button[type="submit"]')).click();

    errorMessage = await driver.findElement(By.css(".error"), 10000);
    assert.strictEqual(
      await errorMessage.getText(),
      "Please fill in all required fields.",
      "Expected error message not found."
    );
    console.log("Forum post failure test passed: Forum post created.");
  } catch (error) {
    console.error("Forum post failure test failed:", error);
    throw error;
  }
}

module.exports = { forumPostFailureTest };
