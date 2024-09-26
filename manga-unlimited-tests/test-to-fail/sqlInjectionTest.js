const { Builder, By, until } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");
const assert = require("assert");

(async function sqlInjectionTest() {
  let driver = await new Builder()
    .forBrowser("chrome")
    .setChromeOptions(new chrome.Options())
    .build();

  try {
    await driver.get("http://localhost:5173/login");

    await driver
      .findElement(By.css('input[placeholder="Email or Username"]'))
      .sendKeys("' OR '1'='1'; -- ");
    await driver
      .findElement(By.css('input[placeholder="Password"]'))
      .sendKeys("randompassword");

    await driver.findElement(By.css('button[type="submit"]')).click();

    await driver.wait(until.elementLocated(By.css(".error")), 5000);

    const errorMessage = await driver.findElement(By.css(".error")).getText();
    assert.strictEqual(
      errorMessage,
      "Invalid email/username or password",
      "Error message for SQL injection test not found!"
    );

    console.log(
      "SQL Injection test passed: Proper error handling for invalid credentials."
    );
  } catch (error) {
    console.error("SQL Injection test failed:", error);
  } finally {
    await driver.quit();
  }
})();
