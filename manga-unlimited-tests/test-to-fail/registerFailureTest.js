const { Builder, By, until } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");
const assert = require("assert");

(async function registerFailureTest() {
  let driver = await new Builder()
    .forBrowser("chrome")
    .setChromeOptions(new chrome.Options())
    .build();

  try {
    await driver.get("http://localhost:5173/register");

    await driver
      .findElement(By.css('input[placeholder="Username"]'))
      .sendKeys("ab");
    await driver
      .findElement(By.css('input[placeholder="Email"]'))
      .sendKeys("test1@gmail.com");
    await driver
      .findElement(By.css('input[placeholder="Password"]'))
      .sendKeys("password");
    await driver
      .findElement(By.css('input[placeholder="Confirm Password"]'))
      .sendKeys("password");

    await driver.findElement(By.css('button[type="submit"]')).click();
    const usernameError = await driver.wait(
      until.elementLocated(By.css(".error")),
      5000
    );
    const usernameErrorText = await usernameError.getText();
    assert.strictEqual(
      usernameErrorText,
      "Username must be 3-15 characters long and can only contain letters, numbers, and underscores.",
      "Expected username validation error not found."
    );
    await driver.navigate().refresh();

    await driver
      .findElement(By.css('input[placeholder="Username"]'))
      .sendKeys("validusername");
    await driver
      .findElement(By.css('input[placeholder="Email"]'))
      .sendKeys("invalid-email@dwadaw");
    await driver
      .findElement(By.css('input[placeholder="Password"]'))
      .sendKeys("password");
    await driver
      .findElement(By.css('input[placeholder="Confirm Password"]'))
      .sendKeys("password");

    await driver.findElement(By.css('button[type="submit"]')).click();
    const emailError = await driver.wait(
      until.elementLocated(By.css(".error")),
      5000
    );
    const emailErrorText = await emailError.getText();
    assert.strictEqual(
      emailErrorText,
      "Email is invalid.",
      "Expected email validation error not found."
    );
    await driver.navigate().refresh();

    await driver
      .findElement(By.css('input[placeholder="Username"]'))
      .sendKeys("validusername");
    await driver
      .findElement(By.css('input[placeholder="Email"]'))
      .sendKeys("test2@gmail.com");
    await driver
      .findElement(By.css('input[placeholder="Password"]'))
      .sendKeys("short");
    await driver
      .findElement(By.css('input[placeholder="Confirm Password"]'))
      .sendKeys("short");

    await driver.findElement(By.css('button[type="submit"]')).click();
    const passwordError = await driver.wait(
      until.elementLocated(By.css(".error")),
      5000
    );
    const passwordErrorText = await passwordError.getText();
    assert.strictEqual(
      passwordErrorText,
      "Password must be at least 8 characters long and can only contain letters, numbers, and underscores.",
      "Expected password validation error not found."
    );
    await driver.navigate().refresh();
    await driver
      .findElement(By.css('input[placeholder="Username"]'))
      .sendKeys("validusername");
    await driver
      .findElement(By.css('input[placeholder="Email"]'))
      .sendKeys("test3@gmail.com");
    await driver
      .findElement(By.css('input[placeholder="Password"]'))
      .sendKeys("password");
    await driver
      .findElement(By.css('input[placeholder="Confirm Password"]'))
      .sendKeys("differentpassword");

    await driver.findElement(By.css('button[type="submit"]')).click();
    const passwordMismatchError = await driver.wait(
      until.elementLocated(By.css(".error")),
      5000
    );
    const passwordMismatchErrorText = await passwordMismatchError.getText();
    assert.strictEqual(
      passwordMismatchErrorText,
      "Passwords do not match.",
      "Expected password mismatch error not found."
    );
    await driver.navigate().refresh();

    await driver
      .findElement(By.css('input[placeholder="Username"]'))
      .sendKeys("existinguser");
    await driver
      .findElement(By.css('input[placeholder="Email"]'))
      .sendKeys("uniqueemail@gmail.com");
    await driver
      .findElement(By.css('input[placeholder="Password"]'))
      .sendKeys("password");
    await driver
      .findElement(By.css('input[placeholder="Confirm Password"]'))
      .sendKeys("password");

    await driver.findElement(By.css('button[type="submit"]')).click();
    const existingUserError = await driver.wait(
      until.elementLocated(By.css(".error")),
      5000
    );
    const existingUserErrorText = await existingUserError.getText();
    assert.strictEqual(
      existingUserErrorText,
      "Username already exists.",
      "Expected existing user error not found."
    );
    await driver.navigate().refresh();

    await driver
      .findElement(By.css('input[placeholder="Username"]'))
      .sendKeys("nonexistinguser");
    await driver
      .findElement(By.css('input[placeholder="Email"]'))
      .sendKeys("cartersarre7@gmail.com");
    await driver
      .findElement(By.css('input[placeholder="Password"]'))
      .sendKeys("password");
    await driver
      .findElement(By.css('input[placeholder="Confirm Password"]'))
      .sendKeys("password");

    await driver.findElement(By.css('button[type="submit"]')).click();
    const existingEmailError = await driver.wait(
      until.elementLocated(By.css(".error")),
      5000
    );
    const existingEmailErrorText = await existingEmailError.getText();
    assert.strictEqual(
      existingEmailErrorText,
      "Email is already in use.",
      "Expected existing email error not found."
    );

    console.log("Register Failure test passed: Correct error messages found.");
  } catch (error) {
    console.error("Test failed: ", error);
  } finally {
    await driver.quit();
  }
})();
