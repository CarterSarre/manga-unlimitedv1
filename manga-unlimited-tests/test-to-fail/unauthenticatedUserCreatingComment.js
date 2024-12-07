const { Builder, By, until } = require("selenium-webdriver");
const assert = require("assert");

async function unauthenticatedUserCreatingComment(driver) {
  try {
    await driver.get("http://localhost:5173/forums/200");

    await driver.wait(
      until.elementLocated(By.css(".enitity-comments-wrapper")),
      10000
    );

    let commentInput = await driver.findElement(
      By.css("textarea.comment-input")
    );
    await commentInput.sendKeys("This is a test comment");
    await driver.findElement(By.css("button.comment-submit-button")).click();

    await driver.wait(until.urlIs("http://localhost:5173/login"), 10000);

    let currentUrl = await driver.getCurrentUrl();
    assert.strictEqual(currentUrl, "http://localhost:5173/login");

    console.log(
      "Unauthenticated user adding new forum post test passed: Redirected to login page when not logged in."
    );
  } catch (error) {
    console.error("Unauthenticated user adding new forum test failed: ", error);
    throw error;
  }
}

module.exports = { unauthenticatedUserCreatingComment };
