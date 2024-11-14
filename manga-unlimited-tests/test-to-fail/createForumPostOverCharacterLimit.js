const { Builder, By, until } = require("selenium-webdriver");
const assert = require("assert");

async function createForumPostOverCharacterLimit(driver) {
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

    await driver.get("http://localhost:5173/forums/new-post");

    await driver
      .findElement(By.css('input[name="title"]'))
      .sendKeys(
        "adwadwadwadwadwadgwadyghwauydgwauydgwauydgwaduyawgduywagduyawgduywagduywagdawuygdawuydgawuy"
      );

    await driver
      .findElement(By.css('textarea[name="description"]'))
      .sendKeys("awd");

    await driver.findElement(By.css('button[type="submit"]')).click();

    await driver.wait(until.elementLocated(By.css(".error")), 10000);

    let errorMessage = await driver.findElement(By.css(".error"));
    assert.strictEqual(
      await errorMessage.getText(),
      "Title must be less than 50 characters.",
      "Expected error message not found."
    );

    await driver.findElement(By.css('input[name="title"]')).clear();
    await driver
      .findElement(By.css('input[name="title"]'))
      .sendKeys("test title");

    await driver.findElement(By.css('textarea[name="description"]')).clear();
    await driver
      .findElement(By.css('textarea[name="description"]'))
      .sendKeys(
        "In a quiet coastal village, a small lighthouse stood at the edge of the rocky shore, its beacon a solitary guide for ships navigating the misty sea. Every evening, as waves crashed against the cliffs, locals would gather around, sharing tales of long-lost sailors and mysterious lights on the water. Some believed it was a ghost ship, forever lost, while others claimed it was the spirits of the ocean, guarding their territory. As the light swept across the dark horizon, it seemed to hold all the secrets of the sea, waiting to be revealed."
      );

    await driver.findElement(By.css('button[type="submit"]')).click();

    await driver.wait(until.elementLocated(By.css(".error")), 10000);

    errorMessage = await driver.findElement(By.css(".error"));
    assert.strictEqual(
      await errorMessage.getText(),
      "Description must be less than 500 characters.",
      "Expected error message not found."
    );

    console.log("Create forum post over character limit test passed.");
  } catch (error) {
    console.error("Create forum postover character limit test failed: ", error);
    throw error;
  }
}

module.exports = { createForumPostOverCharacterLimit };
