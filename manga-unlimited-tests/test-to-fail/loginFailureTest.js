const { Builder, By, until } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");
const assert = require("assert");

async function loginFailureTest(driver) {
  try {
    await driver.get("http://localhost:5173/login");

    await driver
      .findElement(By.css('input[placeholder="Email or Username"]'))
      .sendKeys("validusername");

    await driver
      .findElement(By.css('input[placeholder="Password"]'))
      .sendKeys("password");

    await driver.findElement(By.css('button[type="submit"]')).click();

    const errorMessage = await driver.wait(
      until.elementLocated(By.css(".error")),
      5000
    );
    const errorText = await errorMessage.getText();
    assert.strictEqual(
      errorText,
      "Invalid email/username or password",
      "Error message for invalid credentials not found!"
    );

    console.log(
      "Login failure test passed: Correct error message displayed for invalid credentials."
    );
  } catch (error) {
    console.error("Login failure test failed:", error);
    throw error;
  }
}

module.exports = { loginFailureTest };
