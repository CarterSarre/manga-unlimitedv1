const { Builder, By, until } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");

async function forgotPasswordTest(driver) {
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
    console.error(`Forgot Password test failed: ${error}`);
    throw error;
  }
}

module.exports = { forgotPasswordTest };
