export const fetchData = async (url, options) => {
  try {
    const response = await fetch(url, options);

    if (!response.ok) {
      // Check if the response contains JSON error details
      const errorContent = await response.text();
      const errorMessage = errorContent
        ? JSON.parse(errorContent).error || errorContent
        : "API request failed.";
      throw new Error(errorMessage);
    }

    // Try to parse JSON if the response is not empty
    const text = await response.text();
    if (text) {
      return JSON.parse(text);
    } else {
      return {};
    }
  } catch (error) {
    console.error("API Fetch Error:", error);
    throw error; // Re-throw the error to be handled by the caller
  }
};
