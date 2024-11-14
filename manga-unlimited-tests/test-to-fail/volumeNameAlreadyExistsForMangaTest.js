const { Builder, By, until } = require("selenium-webdriver");
const assert = require("assert");

async function volumeNameAlreadyExistsForMangaTest(driver) {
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
      .sendKeys("Test Volume");
    await driver.findElement(By.css('input[name="author"]')).sendKeys("Author");
    await driver.findElement(By.css('input[name="genre"]')).sendKeys("Genre");
    await driver
      .findElement(By.css('textarea[name="synopsis"]'))
      .sendKeys("Synopsis");
    await driver
      .findElement(By.css('input[name="publishDate"]'))
      .sendKeys("21-10-2024");
    await driver
      .findElement(By.css('input[name="coverImage"]'))
      .sendKeys("https://CoverImage.jpg");

    await driver.findElement(By.css('button[type="submit"]')).click();

    await driver.wait(until.elementLocated(By.css(".error")), 10000);

    let errorMessage = await driver.findElement(By.css(".error"));
    assert.strictEqual(
      await errorMessage.getText(),
      "A volume with this title already exists for this manga.",
      "Expected error message not found."
    );

    console.log(
      "Volume name already exists for manga test passed: Correct error message found."
    );
  } catch (error) {
    console.error("Volume name already exists for manga test failed: ", error);
    throw error;
  }
}

module.exports = { volumeNameAlreadyExistsForMangaTest };
