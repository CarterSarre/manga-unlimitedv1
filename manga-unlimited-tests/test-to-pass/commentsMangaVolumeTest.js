const { Builder, By, until } = require("selenium-webdriver");
const assert = require("assert");

async function testCommentSection(driver) {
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

    // Wait for comment section to load
    await driver.wait(
      until.elementLocated(By.css(".enitity-comments-wrapper")),
      10000
    );

    // Post a new comment
    let commentInput = await driver.findElement(
      By.css("textarea.comment-input")
    );
    await commentInput.sendKeys("This is a test comment");
    await driver.findElement(By.css("button.comment-submit-button")).click();

    await driver.sleep(1000);

    let newComment = await driver.findElement(
      By.xpath("//p[text()='This is a test comment']")
    );
    assert(newComment, "Failed to find the posted comment");

    let editButton = await driver.findElement(By.css(".pencil-icon"));
    await editButton.click();

    let editInput = await driver.findElement(
      By.css("textarea.comment-edit-input")
    );
    await editInput.clear();
    await editInput.sendKeys("This is an edited comment");
    await driver.findElement(By.css(".save-button")).click();

    await driver.sleep(1000);
    let editedComment = await driver.findElement(
      By.xpath("//p[text()='This is an edited comment']")
    );
    assert(editedComment, "Failed to find the edited comment");

    let deleteButton = await driver.findElement(By.css(".trash-icon"));
    await deleteButton.click();

    await driver.findElement(By.css(".delete")).click();

    await driver.sleep(1000);
    let commentStillExists = await driver.findElements(
      By.xpath("//p[text()='This is an edited comment']")
    );
    assert(commentStillExists.length === 0, "Failed to delete the comment");

    await driver.get("http://localhost:5173/manga/100/volume/100");

    await driver.wait(
      until.elementLocated(By.css(".enitity-comments-wrapper")),
      10000
    );

    // Post a new comment
    commentInput = await driver.findElement(By.css("textarea.comment-input"));
    await commentInput.sendKeys("This is a test comment");
    await driver.findElement(By.css("button.comment-submit-button")).click();

    await driver.sleep(1000);

    newComment = await driver.findElement(
      By.xpath("//p[text()='This is a test comment']")
    );
    assert(newComment, "Failed to find the posted comment");

    editButton = await driver.findElement(By.css(".pencil-icon"));
    await editButton.click();

    editInput = await driver.findElement(By.css("textarea.comment-edit-input"));
    await editInput.clear();
    await editInput.sendKeys("This is an edited comment");
    await driver.findElement(By.css(".save-button")).click();

    await driver.sleep(1000);
    editedComment = await driver.findElement(
      By.xpath("//p[text()='This is an edited comment']")
    );
    assert(editedComment, "Failed to find the edited comment");

    deleteButton = await driver.findElement(By.css(".trash-icon"));
    await deleteButton.click();

    await driver.findElement(By.css(".delete")).click();

    await driver.sleep(1000);
    commentStillExists = await driver.findElements(
      By.xpath("//p[text()='This is an edited comment']")
    );
    assert(commentStillExists.length === 0, "Failed to delete the comment");

    console.log(
      "Manga and Volume Comments test passed: Post, edit, and delete comments work correctly."
    );
  } catch (error) {
    console.error("Comment section test failed:", error);
    throw error;
  }
}

module.exports = { testCommentSection };
