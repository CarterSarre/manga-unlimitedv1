const { Builder, By, until } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");
const assert = require("assert");

(async function xssFailureTest() {
  let driver = await new Builder()
    .forBrowser("chrome")
    .setChromeOptions(new chrome.Options())
    .build();

  try {
    await driver.get("http://localhost:5173/login");

    await driver
      .findElement(By.css('input[placeholder="Email or Username"]'))
      .sendKeys("<script>alert('XSS on Login');</script>");

    await driver
      .findElement(By.css('input[placeholder="Password"]'))
      .sendKeys("password");

    await driver.findElement(By.css('button[type="submit"]')).click();

    await driver.sleep(2000);

    const currentUrl = await driver.getCurrentUrl();
    assert.strictEqual(
      currentUrl,
      "http://localhost:5173/login",
      "Login succeeded unexpectedly; potential XSS vulnerability."
    );

    console.log(
      "XSS login test completed. Check for any alerts or unexpected behavior."
    );
  } catch (error) {
    console.error("XSS test failed:", error);
  } finally {
    await driver.quit();
  }
})();
