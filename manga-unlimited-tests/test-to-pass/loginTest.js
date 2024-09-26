const { Builder, By, until } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");
const assert = require("assert");

(async function loginTest() {
  let driver = await new Builder()
    .forBrowser("chrome")
    .setChromeOptions(new chrome.Options())
    .build();

  try {
    await driver.get("http://localhost:5173/login");

    await driver
      .findElement(By.css('input[placeholder="Email or Username"]'))
      .sendKeys("cartersarre7@gmail.com");

    await driver
      .findElement(By.css('input[placeholder="Password"]'))
      .sendKeys("password");

    await driver.findElement(By.css('button[type="submit"]')).click();

    const successMessage = await driver.wait(
      until.elementLocated(By.css(".success")),
      5000
    );
    assert.ok(successMessage, "Success message not found!");

    await driver.wait(until.urlIs("http://localhost:5173/"), 10000);

    const currentUrl = await driver.getCurrentUrl();
    assert.strictEqual(
      currentUrl,
      "http://localhost:5173/",
      "Login failed, not redirected to homepage"
    );

    console.log(
      "Login test passed: User successfully logged in and redirected to homepage."
    );
  } catch (error) {
    console.error("Login test failed:", error);
  } finally {
    await driver.quit();
  }
})();
