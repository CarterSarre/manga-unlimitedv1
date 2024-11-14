const { Builder, By, until } = require("selenium-webdriver");
const assert = require("assert");

async function createCommentOverCharacterLimit(driver) {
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

    await driver.get("http://localhost:5173/forums/189");

    await driver
      .findElement(By.className("comment-input"))
      .sendKeys(
        "The sun set over the quiet town, casting long shadows as a cool breeze rustled through the trees. Streetlights flickered on, illuminating the paths where people walked, lost in thought. Somewhere, a lone dog barked, echoing in the distance as night settled in. Peaceful moments.The sun set over the quiet town, casting long shadows as a cool breeze rustled through the trees. Streetlights flickered on, illuminating the paths where people walked, lost in thought. Somewhere, a lone dog barked, echoing in the distance as night settled in. Peaceful moments."
      );

    await driver.findElement(By.css("button.comment-submit-button")).click();

    await driver.wait(until.elementLocated(By.css(".error")), 10000);

    let errorMessage = await driver.findElement(By.css(".error"));
    assert.strictEqual(
      await errorMessage.getText(),
      "Comment exceeds 255 characters",
      "Expected error message not found."
    );

    console.log("Create comment over character limit test passed.");
  } catch (error) {
    console.error("Create comment over character limit test failed: ", error);
    throw error;
  }
}

module.exports = { createCommentOverCharacterLimit };
