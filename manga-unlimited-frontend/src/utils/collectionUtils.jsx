import { fetchData } from "./apiUtils";

/**
 * Update collection status for a manga
 * @param {string} apiUrl - The API URL
 * @param {string} userId - The user ID
 * @param {string} mangaId - The manga ID
 * @param {string} method - The HTTP method to use
 * @returns {Promise<void>} A promise that resolves when the collection status is updated
 */
export const updateVolumesCollectionStatus = async (
  apiUrl,
  mangaId,
  userId,
  setVolumeList
) => {
  const url = `${apiUrl}/collection/manga/${mangaId}/user/${userId}/volumes`;
  await fetchData(url, { method: "DELETE" });

  setVolumeList((volumes) =>
    volumes.map((volume) => ({
      ...volume,
      isCollected: false,
    }))
  );
};

/**
 * Update collection status for a volume
 * @param {string} apiUrl - The API URL
 * @param {string} userId - The user ID
 * @param {string} volumeId - The volume ID
 * @param {string} method - The HTTP method to use
 * @returns {Promise<void>} A promise that resolves when the collection status is updated
 */
export const updateMangaCollectionStatus = async (
  apiUrl,
  userId,
  mangaId,
  method
) => {
  const url = `${apiUrl}/collection/${userId}/${mangaId}`;
  return fetchData(url, { method });
};
