const { Builder, By, until } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");
const assert = require("assert");

async function volumeDetailsTest(driver) {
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

    await driver.get("http://localhost:5173/manga/100/volume/100");

    await driver.sleep(1000);

    let title = await driver
      .findElement(By.css(".volume-item-title"))
      .getText();
    let author = await driver
      .findElement(By.css(".volume-item-author"))
      .getText();
    let genre = await driver
      .findElement(By.css(".volume-item-genres"))
      .getText();
    let published = await driver
      .findElement(By.css(".volume-item-publish-date"))
      .getText();
    let synopsis = await driver
      .findElement(By.css(".volume-item-synopsis"))
      .getText();

    assert.strictEqual(
      title,
      "One Piece Vol. 1: Romance Dawn",
      "Volume title is incorrect."
    );
    assert.strictEqual(
      author,
      "Author: Eiichiro Oda",
      "Volume author is incorrect."
    );
    assert.strictEqual(
      genre,
      "Genre: Adventure, Fantasy, Action",
      "Volume genres are incorrect."
    );
    assert.strictEqual(
      published,
      "Published: September 2nd, 2003",
      "Volume publish date is incorrect."
    );
    assert.strictEqual(
      synopsis,
      'Synopsis: As a child, Monkey D. Luffy was inspired to become a pirate by listening to the tales of the buccaneer "Red-Haired" Shanks. But his life changed when Luffy accidentally ate the Gum-Gum Devil Fruit and gained the power to stretch like rubber...at the cost of never being able to swim again! Years later, still vowing to become the king of the pirates, Luffy sets out on his adventure...one guy alone in a rowboat, in search of the legendary "One Piece," said to be the greatest treasure in the world...',
      "Volume synopsis is incorrect."
    );

    let collectButton = await driver.findElement(
      By.css(".collect-button.collect")
    );

    if (collectButton) {
      await collectButton.click();
      await driver.sleep(1000);
    }

    let buttonText = await collectButton.getText();

    assert.strictEqual(
      buttonText,
      "Remove from Collection",
      "The button text should change to 'Remove from Collection'."
    );

    let statusDropdown = await driver.findElement(By.css(".status-dropdown"));

    let initialValue = await statusDropdown.getAttribute("value");
    assert.strictEqual(initialValue, "", "Initial status should be empty.");

    await statusDropdown.findElement(By.css('option[value="reading"]')).click();
    let selectedValue = await statusDropdown.getAttribute("value");
    assert.strictEqual(
      selectedValue,
      "reading",
      "Selected status should be 'Reading'."
    );

    await statusDropdown.findElement(By.css('option[value="read"]')).click();
    selectedValue = await statusDropdown.getAttribute("value");
    assert.strictEqual(
      selectedValue,
      "read",
      "Selected status should be 'Read'."
    );

    await statusDropdown
      .findElement(By.css('option[value="plan to read"]'))
      .click();
    selectedValue = await statusDropdown.getAttribute("value");
    assert.strictEqual(
      selectedValue,
      "plan to read",
      "Selected status should be 'Plan to Read'."
    );

    let uncollectButton = await driver.findElement(
      By.css(".collect-button.collected")
    );
    await uncollectButton.click();

    await driver.sleep(1000);

    buttonText = await uncollectButton.getText();

    assert.strictEqual(
      buttonText,
      "Add to Collection",
      "The button text should change back to 'Add to Collection'."
    );

    console.log(
      "Volume Details test passed: Volume details displayed correctly, collection works, and status works correctly."
    );
  } catch (error) {
    console.error("Volume Details test failed:", error);
  }
}

module.exports = { volumeDetailsTest };
