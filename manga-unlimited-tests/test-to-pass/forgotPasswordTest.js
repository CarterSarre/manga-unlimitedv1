const { Builder, By, until } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");

(async function forgotPasswordTest() {
  let driver = await new Builder()
    .forBrowser("chrome")
    .setChromeOptions(new chrome.Options())
    .build();

  try {
    await driver.get("http://localhost:5173/forgot-password");

    const timeStamp = Date.now();

    await driver
      .findElement(By.css('input[placeholder="Email"]'))
      .sendKeys(timeStamp + "@gmail.com");

    await driver.findElement(By.css('button[type="submit"]')).click();

    const successMessage = await driver.wait(
      until.elementLocated(By.css(".success")),
      5000
    );

    if (successMessage) {
      console.log("Success message found!");
    } else {
      throw new Error("Success message not found!");
    }

    console.log("Forgot Password test passed!");
  } catch (error) {
    console.error(`Test failed: ${error}`);
  } finally {
    await driver.quit();
  }
})();
