const { Builder, By, until } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");
const assert = require("assert");

async function mangaDetailsTest(driver) {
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

    await driver.get("http://localhost:5173/manga/100");

    await driver.wait(until.elementLocated(By.css(".manga-item-title")), 5000);

    let title = await driver.findElement(By.css(".manga-item-title")).getText();
    let author = await driver
      .findElement(By.css(".manga-item-author"))
      .getText();
    let genre = await driver
      .findElement(By.css(".manga-item-genres"))
      .getText();
    let published = await driver
      .findElement(By.css(".manga-item-publish-date"))
      .getText();
    let synopsis = await driver
      .findElement(By.css(".manga-item-synopsis"))
      .getText();

    assert.strictEqual(title, "One Piece", "Manga title is incorrect.");
    assert.strictEqual(
      author,
      "Author: Eiichiro Oda",
      "Manga author is incorrect."
    );
    assert.strictEqual(
      genre,
      "Genre: Adventure, Fantasy, Action",
      "Manga genres are incorrect."
    );
    assert.strictEqual(
      published,
      "Published: July 22nd, 1997",
      "Manga publish date is incorrect."
    );
    assert.strictEqual(
      synopsis,
      'Synopsis: Gol D. Roger, a man referred to as the "Pirate King," is set to be executed by the World Government. But just before his demise, he confirms the existence of a great treasure, One Piece, located somewhere within the vast ocean known as the Grand Line. Announcing that One Piece can be claimed by anyone worthy enough to reach it, the Pirate King is executed and the Great Age of Pirates begins. Twenty-two years later, a young man by the name of Monkey D. Luffy is ready to embark on his own adventure, searching for One Piece and striving to become the new Pirate King. Armed with just a straw hat, a small boat, and an elastic body, he sets out on a fantastic journey to gather his own crew and a worthy ship that will take them across the Grand Line to claim the greatest status on the high seas.',
      "Manga synopsis is incorrect."
    );

    let volumeItems = await driver.findElements(By.css(".volume-item"));

    assert.strictEqual(
      volumeItems.length,
      106,
      `Expected 106 volumes, but found ${volumeItems.length}.`
    );

    await volumeItems[0].click();
    await driver.wait(until.urlContains("/volume/"), 5000);

    const volumeTitleElement = await driver.wait(
      until.elementLocated(By.css(".volume-item-title")),
      10000
    );

    await driver.wait(until.elementIsVisible(volumeTitleElement), 10000);

    let volumeTitle = await driver
      .findElement(By.css(".volume-item-title"))
      .getText();
    assert.strictEqual(
      volumeTitle,
      "One Piece Vol. 1: Romance Dawn",
      "Volume navigation failed or title is incorrect."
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
      "Manga Details test passed: Manga details displayed correctly, volume count is correct, volume navigation works and collection works."
    );
  } catch (error) {
    console.error("Manga Details test failed:", error);
  }
}

module.exports = { mangaDetailsTest };
