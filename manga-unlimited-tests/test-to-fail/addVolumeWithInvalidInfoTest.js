const { Builder, By, until } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");
const assert = require("assert");

async function addVolumeWithInvalidInfoTest(driver) {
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

    await driver.get("http://localhost:5173/manga/165");

    await driver.wait(until.elementLocated(By.css(".add-new-volume")), 10000);

    await driver.findElement(By.css(".add-new-volume")).click();

    await driver
      .findElement(By.css('input[name="title"]'))
      .sendKeys("Invalid Title");
    await driver
      .findElement(By.css('input[name="author"]'))
      .sendKeys("Invalid Author");
    await driver
      .findElement(By.css('input[name="genre"]'))
      .sendKeys("Invalid Genre");
    await driver
      .findElement(By.css('textarea[name="synopsis"]'))
      .sendKeys("Invalid Synopsis");
    await driver
      .findElement(By.css('input[name="publishDate"]'))
      .sendKeys("21-10-2024");
    await driver
      .findElement(By.css('input[name="coverImage"]'))
      .sendKeys("https://invalidImage.webp");

    await driver.findElement(By.css('button[type="submit"]')).click();

    await driver.wait(until.elementLocated(By.css(".error")), 10000);

    let errorMessage = await driver.findElement(By.css(".error"));
    assert.strictEqual(
      await errorMessage.getText(),
      "Cover image URL must end with .jpg, .jpeg, or .png",
      "Expected error message not found."
    );

    console.log(
      "Volume with invalid information test passed: Correct error messages found."
    );
  } catch (error) {
    console.error("Volume with invalid information test: ", error);
    throw error;
  }
}

module.exports = { addVolumeWithInvalidInfoTest };
