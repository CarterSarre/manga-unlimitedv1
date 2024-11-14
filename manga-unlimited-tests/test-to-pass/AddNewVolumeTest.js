const { Builder, By, until } = require("selenium-webdriver");
const assert = require("assert");

async function addNewVolumeTest(driver) {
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
      .sendKeys("Test Volume" + Date.now());
    await driver
      .findElement(By.css('input[name="author"]'))
      .sendKeys("Test Author");
    await driver
      .findElement(By.css('input[name="genre"]'))
      .sendKeys("Adventure, Fantasy");
    await driver
      .findElement(By.css('textarea[name="synopsis"]'))
      .sendKeys("This is a test synopsis for the volume.");
    await driver
      .findElement(By.css('input[name="publishDate"]'))
      .sendKeys("21-10-2024");
    await driver
      .findElement(By.css('input[name="coverImage"]'))
      .sendKeys("https://test.jpg");

    await driver.findElement(By.css('button[type="submit"]')).click();

    await driver.wait(until.elementLocated(By.css(".success")), 10000);

    let successMessage = await driver.findElement(By.css(".success"));
    assert.strictEqual(
      await successMessage.getText(),
      "Volume added successfully!",
      "Failed to add volume successfully."
    );

    console.log("Add New Volume test passed: New volume added successfully.");
  } catch (error) {
    console.error("Add New Volume test failed:", error);
    throw error;
  }
}

module.exports = { addNewVolumeTest };
