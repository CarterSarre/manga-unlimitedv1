const { Builder, By, until } = require("selenium-webdriver");
const assert = require("assert");

async function editForumPostTest(driver) {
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

    await driver.get("http://localhost:5173/forums/edit/186");

    await driver.findElement(By.css('input[name="title"]')).sendKeys(" Edited");

    await driver
      .findElement(By.css('textarea[name="description"]'))
      .sendKeys("Edited");

    await driver.findElement(By.css('button[type="submit"]')).click();

    await driver.wait(until.elementLocated(By.css(".success")), 10000);

    let successMessage = await driver.findElement(By.css(".success"));
    assert.strictEqual(
      await successMessage.getText(),
      "Forum post edited successfully!",
      "Failed to edit forum post successfully."
    );

    console.log("Edit forum post test passed: Forum post edited.");
  } catch (error) {
    console.error("Edit forum post test failed:", error);
    throw error;
  }
}

module.exports = { editForumPostTest };
