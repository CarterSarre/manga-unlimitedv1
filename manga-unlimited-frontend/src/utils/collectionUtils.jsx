import { fetchData } from "./apiUtils";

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

export const updateMangaCollectionStatus = async (
  apiUrl,
  userId,
  mangaId,
  method
) => {
  const url = `${apiUrl}/collection/${userId}/${mangaId}`;
  return fetchData(url, { method });
};
