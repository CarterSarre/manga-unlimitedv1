/**
 * Fetch comments for an entity
 * @param {string} apiUrl - The API URL
 * @param {string} entityId - The entity ID
 * @param {string} entityType - The entity type
 * @returns {Promise<object[]>} An array of comments
 */
export const fetchComments = async (apiUrl, entityId, entityType) => {
  try {
    const response = await fetch(
      `${apiUrl}/${entityType}/${entityId}/comments`
    );
    if (!response.ok) {
      throw new Error("Failed to fetch comments.");
    }
    return await response.json();
  } catch (error) {
    console.error("Error fetching comments:", error);
    throw error;
  }
};

/**
 * Post a comment for an entity
 * @param {string} apiUrl - The API URL
 * @param {string} entityId - The entity ID
 * @param {string} userId - The user ID
 * @param {string} commentText - The comment text
 * @param {string} entityType - The entity type
 * @returns {Promise<object>} The posted comment
 */
export const postComment = async (
  apiUrl,
  entityId,
  userId,
  commentText,
  entityType
) => {
  try {
    const response = await fetch(
      `${apiUrl}/${entityType}/${entityId}/comments`,
      {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({ user_id: userId, comment: commentText }),
      }
    );

    if (!response.ok) {
      const errorData = await response.json();
      throw new Error(errorData.error || "Failed to post comment.");
    }

    return await response.json();
  } catch (error) {
    console.error("Error posting comment:", error);
    throw error;
  }
};

export const updateComment = async (
  apiUrl,
  entityId,
  commentId,
  updatedComment,
  entityType
) => {
  try {
    const response = await fetch(
      `${apiUrl}/${entityType}/${entityId}/comment/${commentId}`,
      {
        method: "PUT",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({ comment: updatedComment }),
      }
    );

    if (!response.ok) {
      const errorData = await response.json();
      throw new Error(errorData.error || "Failed to update comment.");
    }

    return await response.json();
  } catch (error) {
    console.error("Error updating comment:", error);
    throw error;
  }
};

export const deleteComment = async (
  apiUrl,
  entityId,
  commentId,
  entityType
) => {
  try {
    const response = await fetch(
      `${apiUrl}/${entityType}/${entityId}/comment/${commentId}`,
      { method: "DELETE" }
    );

    if (!response.ok) {
      const errorData = await response.json();
      throw new Error(errorData.error || "Failed to delete comment.");
    }

    return true;
  } catch (error) {
    console.error("Error deleting comment:", error);
    throw error;
  }
};
