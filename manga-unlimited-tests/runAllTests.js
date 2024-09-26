const { Builder, By, until } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");

require("./test-to-pass/loginTest");
require("./test-to-pass/registerTest");
require("./test-to-pass/searchbarTest");
require("./test-to-pass/loadHomePageTest");
require("./test-to-pass/navbarTest");
require("./test-to-fail/loginFailureTest");
require("./test-to-fail/registerFailureTest");
require("./test-to-fail/sqlInjectionTest");
require("./test-to-fail/xssFailureTest");

(async function runAllTests() {
  let driver = await new Builder()
    .forBrowser("chrome")
    .setChromeOptions(new chrome.Options())
    .build();

  try {
    await loginTest();
    await registerTest();
    await searchbarTest();
    await loadHomePageTest();
    await navbarTest();
    await loginFailureTest();
    await registerFailureTest();
    await sqlInjectionTest();
    await xssFailureTest();
    console.log("All tests passed!");
  } catch (error) {
    console.error("One or more tests failed:", error);
  } finally {
    await driver.quit();
  }
})();
