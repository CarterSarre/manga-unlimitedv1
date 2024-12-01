const { Builder, By, until } = require("selenium-webdriver");
const assert = require("assert");

async function adminToolsProfileTest(driver) {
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

    await driver.get("http://localhost:5173/user/profile");
    await driver.wait(until.elementLocated(By.className("admin-tools")), 5000);

    await driver
      .findElement(By.css("a[href='/admin/manga/featured/edit']"))
      .click();

    let currentUrl = await driver.getCurrentUrl();

    assert(
      currentUrl.includes("/admin/manga/featured/edit"),
      "Admin tools profile links do not work."
    );

    await driver.navigate().back();

    await driver.wait(until.elementLocated(By.className("admin-tools")), 5000);

    await driver.findElement(By.css("a[href='/admin/manga/new']")).click();

    currentUrl = await driver.getCurrentUrl();

    assert(
      currentUrl.includes("/admin/manga/new"),
      "Admin tools profile links do not work."
    );

    await driver.navigate().back();

    await driver.wait(until.elementLocated(By.className("admin-tools")), 5000);

    await driver.findElement(By.css("a[href='/admin/volume/new']")).click();

    currentUrl = await driver.getCurrentUrl();

    assert(
      currentUrl.includes("/admin/volume/new"),
      "Admin tools profile links do not work."
    );

    console.log(
      "Admin Tools Profile Test Passed: Admin tools profile links work."
    );
  } catch (error) {
    console.error("Admin Tools Profile Test Failed:", error.message);
    throw error;
  }
}

module.exports = { adminToolsProfileTest };
