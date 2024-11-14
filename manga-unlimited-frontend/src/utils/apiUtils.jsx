/**
 * Fetch data from the API
 * @param {string} url - The URL to fetch data from
 * @param {object} options - The options for the fetch request
 * @returns {Promise<object>} The fetched data
 */
export const fetchData = async (url, options) => {
  try {
    const response = await fetch(url, options);

    if (!response.ok) {
      const errorContent = await response.text();
      const errorMessage = errorContent
        ? JSON.parse(errorContent).error || errorContent
        : "API request failed.";
      throw new Error(errorMessage);
    }

    const text = await response.text();
    if (text) {
      return JSON.parse(text);
    } else {
      return {};
    }
  } catch (error) {
    console.error("API Fetch Error:", error);
    throw error;
  }
};
