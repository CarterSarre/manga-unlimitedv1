const { Builder, By, until } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");

(async function testNavbarOnAllPages() {
  let driver = await new Builder()
    .forBrowser("chrome")
    .setChromeOptions(new chrome.Options())
    .build();

  const routes = [
    "/",
    "/login",
    "/register",
    "/forgot-password",
    "/reset-password/token",
    "/manga/browse",
    "/forums",
    "/forums/new-post",
    "/forums/edit/100",
    "/forums/100",
    "/user/collection",
    "/admin/manga/edit/100",
    "/admin/volume/edit/100",
    "/manga/100",
    "/manga/100/volume/100",
    "/user/profile",
    "/admin/manga/featured/edit",
    "/admin/manga/new",
    "/admin/volume/new",
    "/not-authorized",
    "/random-route",
  ];

  try {
    for (const route of routes) {
      await driver.get(`http://localhost:5173${route}`);

      const navbar = await driver.wait(
        until.elementLocated(By.className("nav")),
        5000
      );
      await navbar.isDisplayed();
    }

    console.log("Navbar test passed: Navbar is displayed on all pages.");
  } catch (error) {
    console.error(`Test failed: ${error}`);
  } finally {
    await driver.quit();
  }
})();
