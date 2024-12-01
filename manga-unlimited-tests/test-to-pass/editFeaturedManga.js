const { Builder, By, until } = require("selenium-webdriver");
const assert = require("assert");

async function editFeaturedMangaTest(driver) {
  try {
    await driver.get("http://localhost:5173/login");
    await driver
      .findElement(By.css('input[placeholder="Email or Username"]'))
      .sendKeys("admin1");
    await driver
      .findElement(By.css('input[placeholder="Password"]'))
      .sendKeys("admin123");
    await driver.findElement(By.css('button[type="submit"]')).click();

    await driver.wait(until.urlIs("http://localhost:5173/"), 10000);

    await driver.get("http://localhost:5173/admin/manga/featured/edit");
    await driver.wait(until.elementLocated(By.css("form")), 5000);

    const mangaDropdowns = await driver.findElements(By.css("select"));

    const selectElement = mangaDropdowns[0];
    const options = await selectElement.findElements(By.tagName("option"));
    let newOption = null;

    for (let option of options) {
      const isDisabled = await option.getAttribute("disabled");
      if (!isDisabled) {
        newOption = option;
        break;
      }
    }

    if (newOption) {
      await newOption.click();
    } else {
      console.log("No available non-disabled options found.");
    }

    const selectedManga = await selectElement.getAttribute("value");

    await driver.findElement(By.css("button[type='submit']")).click();

    await driver.wait(until.elementLocated(By.css(".success")), 5000);

    await driver.get("http://localhost:5173/");
    const featuredMangaItems = await driver.findElements(
      By.css(".featured-manga-item")
    );
    const updatedMangaId = [];
    for (let item of featuredMangaItems) {
      const mangaId = await item.getAttribute("data-manga-id");
      updatedMangaId.push(mangaId);
    }

    assert(
      updatedMangaId.includes(selectedManga),
      "New manga is not featured on the homepage."
    );

    console.log("Edit Featured Manga Test Passed: Featured manga updated.");
  } catch (error) {
    console.error("Edit Featured Manga Test Failed:", error.message);
    throw error;
  }
}

module.exports = { editFeaturedMangaTest };
