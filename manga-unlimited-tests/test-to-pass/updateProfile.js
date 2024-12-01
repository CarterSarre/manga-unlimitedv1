const { Builder, By, until } = require("selenium-webdriver");
const assert = require("assert");

async function updateProfileTest(driver) {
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

    await driver.findElement(By.css('input[name="username"]')).clear();

    await driver
      .findElement(By.css('input[name="username"]'))
      .sendKeys("user2");

    await driver.wait(
      until.elementIsVisible(
        driver.findElement(By.css('button[type="button"]'))
      ),
      5000
    );
    await driver.findElement(By.css('button[type="button"]')).click();

    await driver
      .findElement(By.css('input[name="current_password"]'))
      .sendKeys("user123");

    await driver
      .findElement(By.css('input[name="new_password"]'))
      .sendKeys("user321");

    await driver
      .findElement(By.css('input[name="password_confirm"]'))
      .sendKeys("user321");

    await driver.findElement(By.css('button[type="submit"]')).click();

    await driver.wait(until.elementLocated(By.css(".success")), 5000);

    let successMessage = await driver.findElement(By.css(".success"));
    assert.strictEqual(
      await successMessage.getText(),
      "User details updated successfully",
      "Failed to update profile successfully."
    );

    await driver.wait(
      until.elementIsVisible(driver.findElement(By.css(".profile-button"))),
      5000
    );
    await driver.findElement(By.css(".profile-button")).click();

    await driver.wait(until.elementLocated(By.css(".profile-dropdown")), 5000);

    await driver.wait(
      until.elementLocated(By.xpath("//button[contains(text(),'Logout')]")),
      5000
    );

    await driver
      .findElement(By.xpath("//button[contains(text(),'Logout')]"))
      .click();

    await driver.get("http://localhost:5173/login");
    await driver
      .findElement(By.css('input[placeholder="Email or Username"]'))
      .sendKeys("user2");

    await driver
      .findElement(By.css('input[placeholder="Password"]'))
      .sendKeys("user321");

    await driver.findElement(By.css('button[type="submit"]')).click();

    await driver.wait(until.urlIs("http://localhost:5173/"), 10000);

    await driver.get("http://localhost:5173/user/profile");
    await driver.wait(until.elementLocated(By.className("profile-form")), 5000);

    await driver.findElement(By.css('input[name="username"]')).clear();
    await driver
      .findElement(By.css('input[name="username"]'))
      .sendKeys("user1");

    await driver.findElement(By.css('button[type="button"]')).click();

    await driver
      .findElement(By.css('input[name="current_password"]'))
      .sendKeys("user321");

    await driver
      .findElement(By.css('input[name="new_password"]'))
      .sendKeys("user123");

    await driver
      .findElement(By.css('input[name="password_confirm"]'))
      .sendKeys("user123");

    await driver.findElement(By.css('button[type="submit"]')).click();

    await driver.wait(until.elementLocated(By.css(".success")), 5000);

    successMessage = await driver.findElement(By.css(".success"));
    assert.strictEqual(
      await successMessage.getText(),
      "User details updated successfully",
      "Failed to update profile successfully."
    );

    console.log("Update Profile Test Passed: Profile updated successfully.");
  } catch (error) {
    console.error("Update Profile Test Failed:", error.message);
    throw error;
  }
}

module.exports = { updateProfileTest };
