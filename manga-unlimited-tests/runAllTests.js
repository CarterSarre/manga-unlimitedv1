const { Builder, By, until } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");
const assert = require("assert");

const { loginTest } = require("./test-to-pass/loginTest");
const { registerTest } = require("./test-to-pass/registerTest");
const { searchbarTest } = require("./test-to-pass/searchbarTest");
const { loadHomePageTest } = require("./test-to-pass/loadHomePageTest");
const { navbarTest } = require("./test-to-pass/navbarTest");
const { forgotPasswordTest } = require("./test-to-pass/forgotPasswordTest");
const { loginFailureTest } = require("./test-to-fail/loginFailureTest");
const { registerFailureTest } = require("./test-to-fail/registerFailureTest");
const { sqlInjectionTest } = require("./test-to-fail/sqlInjectionTest");
const { xssFailureTest } = require("./test-to-fail/xssFailureTest");
const {
  searchManageBrowseTest,
} = require("./test-to-pass/searchMangaBrowseTest");
const { loadBrowsePageTest } = require("./test-to-pass/loadBrowsePageTest");
const { filterBrowseManga } = require("./test-to-pass/filterBrowseManga");
const { browsePaginationTest } = require("./test-to-pass/browsePaginationTest");
const {
  invalidManagaSearchTest,
} = require("./test-to-fail/invalidMangaSearchTest");
const {
  loadCollectionPageTest,
} = require("./test-to-pass/loadCollectionPageTest");
const {
  searchMangaCollectionTest,
} = require("./test-to-pass/searchMangaCollectionTest");
const {
  filterCollectionManga,
} = require("./test-to-pass/filterCollectionManaga");
const {
  collectionPaginationTest,
} = require("./test-to-pass/collectionPaginationTest");
const { mangaDetailsTest } = require("./test-to-pass/mangaDetailsTest");
const { volumeDetailsTest } = require("./test-to-pass/volumeDetailsTest");
const {
  testCommentSection,
} = require("./test-to-pass/commentsMangaVolumeTest");
const { addNewMangaTest } = require("./test-to-pass/addNewMangaTest");
const { addNewVolumeTest } = require("./test-to-pass/AddNewVolumeTest");
const {
  addMangaWithInvalidInformation,
} = require("./test-to-fail/addMangaWithInvalidInformation");
const {
  addVolumeWithInvalidInfoTest,
} = require("./test-to-fail/addVolumeWithInvalidInfoTest");
const {
  mangaNameAlreadyExistsTest,
} = require("./test-to-fail/mangaNameAlreadyExistsTest");
const {
  volumeNameAlreadyExistsForMangaTest,
} = require("./test-to-fail/volumeNameAlreadyExistsForMangaTest");
const {
  unauthenticatedUserAddingNewMangaVolumeTest,
} = require("./test-to-fail/unauthenticatedUserAddingNewMangaVolumeTest.js");
const {
  unathorizedUserAddingNewMangaVolumeTest,
} = require("./test-to-fail/unauthorizedUserAddingNewMangaVolumeTest.js");
const { loadForumsPageTest } = require("./test-to-pass/loadBrowsePageTest");
const { loadForumPageTest } = require("./test-to-pass/loadForumPageTest.js");
const {
  loadCreateForumPostTest,
} = require("./test-to-pass/loadCreateForumPostTest.js");
const {
  createNewForumPostTest,
} = require("./test-to-pass/createNewForumPostTest.js");
const { loadForumPostTest } = require("./test-to-pass/loadForumPostTest.js");
const { editForumPostTest } = require("./test-to-pass/editForumPostTest.js");
const { deleteForumPostTest } = require("./test-to-pass/deleteForumPost.js");
const {
  unauthenticatedUserCreatingPost,
} = require("./test-to-fail/unauthenticatedUserCreatingPost.js");
const {
  unauthenticatedUserCreatingComment,
} = require("./test-to-fail/unauthenticatedUserCreatingComment.js");
const {
  createCommentOverCharacterLimit,
} = require("./test-to-fail/createCommentOverCharacterLimit.js");
const {
  createForumPostOverCharacterLimit,
} = require("./test-to-fail/createForumPostOverCharacterLimit.js");
const { commentsForumPost } = require("./test-to-pass/commentsForumPost.js");
const {
  editFeaturedMangaTest,
} = require("./test-to-pass/editFeaturedManga.js");
const {
  adminToolsProfileTest,
} = require("./test-to-pass/adminToolsProfile.js");
const { updateProfileTest } = require("./test-to-pass/updateProfile.js");
const {
  updateProfileFailureTest,
} = require("./test-to-fail/updateProfileFailure.js");
const { loadProfilePageTest } = require("./test-to-pass/loadProfilePage.js");
const {
  loadEditFeaturedMangaTest,
} = require("./test-to-pass/loadEditFeaturedManga.js");
const tests = [
  // loginTest,
  // registerTest,
  // searchbarTest,
  // loadHomePageTest,
  // navbarTest,
  // forgotPasswordTest,
  // loginFailureTest,
  // registerFailureTest,
  // sqlInjectionTest,
  // xssFailureTest,
  // searchManageBrowseTest,
  // Milestone 2 Tests
  // loadBrowsePageTest,
  // filterBrowseManga,
  // browsePaginationTest,
  // invalidManagaSearchTest,
  // loadCollectionPageTest,
  // searchMangaCollectionTest,
  // filterCollectionManga,
  // collectionPaginationTest,
  // mangaDetailsTest,
  // volumeDetailsTest,
  // testCommentSection,
  // addNewMangaTest,
  // addNewVolumeTest,
  // addMangaWithInvalidInformation,
  // addVolumeWithInvalidInfoTest,
  // mangaNameAlreadyExistsTest,
  // volumeNameAlreadyExistsForMangaTest,
  // unauthenticatedUserAddingNewMangaVolumeTest,
  // unathorizedUserAddingNewMangaVolumeTest,
  // Milestone 3 Tests
  // loadForumPageTest,
  // loadCreateForumPostTest,
  // loadForumPostTest,
  // createNewForumPostTest,
  // editForumPostTest,
  // deleteForumPostTest,
  // unauthenticatedUserCreatingPost,
  // unauthenticatedUserCreatingComment,
  // createCommentOverCharacterLimit,
  // createForumPostOverCharacterLimit,
  // commentsForumPost,
  // Milestone 4 Tests
  editFeaturedMangaTest,
  adminToolsProfileTest,
  updateProfileTest,
  updateProfileFailureTest,
  loadProfilePageTest,
  loadEditFeaturedMangaTest,
];

(async function runAllTests() {
  let driver;

  try {
    driver = await new Builder()
      .forBrowser("chrome")
      .setChromeOptions(new chrome.Options().excludeSwitches("enable-logging"))
      .build();

    for (const test of tests) {
      await driver.manage().window().maximize();
      await test(driver);
      driver.quit();
      driver = await new Builder()
        .forBrowser("chrome")
        .setChromeOptions(
          new chrome.Options().excludeSwitches("enable-logging")
        )
        .build();
    }

    console.log("All tests passed!");
  } catch (error) {
    console.error("One or more tests failed:", error);
  } finally {
    await driver.quit();
  }
})();
