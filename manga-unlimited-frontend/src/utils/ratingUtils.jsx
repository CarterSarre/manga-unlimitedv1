import { fetchData } from "./apiUtils";

/**
 * Update rating for a volume
 * @param {string} url - The URL to update the rating for
 * @param {string} method - The HTTP method to use
 * @param {number} rating - The rating to update to
 * @returns {Promise<void>} A promise that resolves when the rating is updated
 */
export const updateRating = async (url, method, rating = null) => {
  const options = {
    method,
    headers:
      rating !== null ? { "Content-Type": "application/json" } : undefined,
    body: rating !== null ? JSON.stringify({ rating }) : undefined,
  };

  return fetchData(url, options);
};
