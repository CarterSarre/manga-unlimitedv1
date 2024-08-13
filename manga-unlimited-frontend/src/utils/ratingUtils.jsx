import { fetchData } from "./apiUtils";

export const updateRating = async (url, method, rating = null) => {
  const options = {
    method,
    headers:
      rating !== null ? { "Content-Type": "application/json" } : undefined,
    body: rating !== null ? JSON.stringify({ rating }) : undefined,
  };

  return fetchData(url, options);
};
