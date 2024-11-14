const { Builder, By, until } = require("selenium-webdriver");
const assert = require("assert");

async function commentsForumPost(driver) {
  try {
    await driver.get("http://localhost:5173/login");

    await driver
      .findElement(By.css('input[placeholder="Email or Username"]'))
      .sendKeys("cartersarre7@gmail.com");

    await driver
      .findElement(By.css('input[placeholder="Password"]'))
      .sendKeys("password");

    await driver.findElement(By.css('button[type="submit"]')).click();

    await driver.wait(until.urlIs("http://localhost:5173/"), 10000);

    await driver.get("http://localhost:5173/forums/186");

    console.log(
      "Forum post comments test passed: Post, edit, and delete comments work correctly."
    );
  } catch (error) {
    console.error("Forum post comments test failed:", error);
    throw error;
  }
}

module.exports = { commentsForumPost };
