const { Builder, By, until } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");
const assert = require("assert");
const { timeStamp } = require("console");

(async function registerTest() {
  let driver = await new Builder()
    .forBrowser("chrome")
    .setChromeOptions(new chrome.Options())
    .build();

  try {
    await driver.get("http://localhost:5173/register");

    const timeStamp = Date.now();

    await driver
      .findElement(By.css('input[placeholder="Username"]'))
      .sendKeys(timeStamp);
    await driver
      .findElement(By.css('input[placeholder="Email"]'))
      .sendKeys(timeStamp + "@gmail.com");
    await driver
      .findElement(By.css('input[placeholder="Password"]'))
      .sendKeys("password");
    await driver
      .findElement(By.css('input[placeholder="Confirm Password"]'))
      .sendKeys("password");

    await driver.findElement(By.css('button[type="submit"]')).click();

    const successMessage = await driver.wait(
      until.elementLocated(By.css(".success")),
      15000
    );
    assert.ok(successMessage, "Success message not found!");

    await driver.wait(until.urlIs("http://localhost:5173/"), 15000);

    const currentUrl = await driver.getCurrentUrl();
    assert.strictEqual(
      currentUrl,
      "http://localhost:5173/",
      "Register failed, not redirected to homepage"
    );
    [];

    console.log("Register test passed: User successfully registered.");
  } catch (error) {
    console.error("Register test failed: ", error);
  } finally {
    await driver.quit();
  }
})();
