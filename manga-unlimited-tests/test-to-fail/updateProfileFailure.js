const { Builder, By, until } = require("selenium-webdriver");
const assert = require("assert");

async function updateProfileFailureTest(driver) {
  try {
    await driver.get("http://localhost:5173/login");
    await driver
      .findElement(By.css('input[placeholder="Email or Username"]'))
      .sendKeys("user1");
    await driver
      .findElement(By.css('input[placeholder="Password"]'))
      .sendKeys("user123");
    await driver.findElement(By.css('button[type="submit"]')).click();
    await driver.wait(until.urlIs("http://localhost:5173/"), 10000);

    await driver.get("http://localhost:5173/user/profile");
    await driver.wait(until.elementLocated(By.className("profile-form")), 5000);

    const usernameField = await driver.findElement(
      By.css('input[name="username"]')
    );
    await usernameField.clear();
    await usernameField.sendKeys("admin1");
    await driver.findElement(By.css('button[type="submit"]')).click();

    let errorMessage = await driver.wait(
      until.elementLocated(By.css(".error")),
      5000
    );
    let errorText = await errorMessage.getText();
    assert.strictEqual(
      errorText,
      "Username is already taken.",
      "Expected error message not found! Expected Error Message: Username is already taken."
    );

    await usernameField.clear();
    await usernameField.sendKeys("user1");
    await driver.findElement(By.css('button[type="button"]')).click();

    const currentPasswordField = await driver.findElement(
      By.css('input[name="current_password"]')
    );
    await currentPasswordField.sendKeys("user12");
    await driver.findElement(By.css('button[type="submit"]')).click();

    errorMessage = await driver.wait(
      until.elementLocated(By.css(".error")),
      5000
    );
    errorText = await errorMessage.getText();
    assert.strictEqual(
      errorText,
      "Please provide current password, new password, and password confirmation.",
      "Expected error message not found! Expected Error Message: Please provide current password, new password, and password confirmation."
    );

    const newPasswordField = await driver.findElement(
      By.css('input[name="new_password"]')
    );
    const confirmPasswordField = await driver.findElement(
      By.css('input[name="password_confirm"]')
    );
    await newPasswordField.sendKeys("user123");
    await confirmPasswordField.sendKeys("user123");
    await driver.findElement(By.css('button[type="submit"]')).click();

    errorMessage = await driver.wait(
      until.elementLocated(By.css(".error")),
      5000
    );
    errorText = await errorMessage.getText();
    assert.strictEqual(
      errorText,
      "Current password is incorrect.",
      "Expected error message not found! Expected Error Message: Current password is incorrect."
    );

    await currentPasswordField.clear();
    await currentPasswordField.sendKeys("user123");
    await driver.findElement(By.css('button[type="submit"]')).click();

    errorMessage = await driver.wait(
      until.elementLocated(By.css(".error")),
      5000
    );
    errorText = await errorMessage.getText();
    assert.strictEqual(
      errorText,
      "New password cannot be the same as the current password.",
      "Expected error message not found! Expected Error Message: New password cannot be the same as the current password."
    );

    await newPasswordField.clear();
    await confirmPasswordField.clear();
    await newPasswordField.sendKeys("newpassword");
    await confirmPasswordField.sendKeys("differentpassword");
    await driver.findElement(By.css('button[type="submit"]')).click();

    errorMessage = await driver.wait(
      until.elementLocated(By.css(".error")),
      5000
    );
    errorText = await errorMessage.getText();
    assert.strictEqual(
      errorText,
      "New password and confirmation do not match.",
      "Expected error message not found! Expected Error Message: New password and confirmation do not match."
    );

    console.log(
      "Update Profile Failure Test Passed: Correect error message displayed as expected."
    );
  } catch (error) {
    console.error("Update Profile failure test failed:", error.message);
    throw error;
  }
}

module.exports = { updateProfileFailureTest };
