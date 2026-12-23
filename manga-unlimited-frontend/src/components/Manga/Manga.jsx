import { useState, useEffect, } from "react";
import { updateRating } from "../../utils/ratingUtils";
import { fetchData } from "../../utils/apiUtils";
import {
  updateVolumesCollectionStatus,
  updateMangaCollectionStatus,
} from "../../utils/collectionUtils";
import { Rating } from "@mui/material";
import { useParams, useNavigate } from "react-router-dom";
import { formatDate } from "../../utils/formatDate";
import { useAuth } from "../../authState";
import "./Manga.css";
import MangaDeleteModal from "../../modals/MangaDeleteModal";
import CommentSection from "../CommentSection/CommentSection";
import CircularProgress from "@mui/material/CircularProgress";

const Manga = () => {
  const apiUrl = import.meta.env.VITE_API_KEY; // Get API URL from environment variable
  const { mangaId } = useParams(); // Get manga ID from URL params
  const { user } = useAuth(); // Get user from auth context
  const navigate = useNavigate(); // Use navigate hook from react-router-dom

  const [isModalOpen, setIsModalOpen] = useState(false); // State for modal open state
  const [manga, setManga] = useState(null); // State for manga data
  const [userRating, setUserRating] = useState(0); // State for user rating
  const [rating, setRating] = useState(0); // State for average user rating
  const [volumeList, setVolumeList] = useState([]); // State for volume list
  const [inCollection, setInCollection] = useState(false); // State for in collection status
  const [buttonText, setButtonText] = useState("Login to add to collection"); // State for button text
  const [success, setSuccess] = useState(""); // State for success message
  const [error, setError] = useState(""); // State for error message
  const [loading, setLoading] = useState(true); // State for loading

  // Fetch manga details and user rating
  useEffect(() => {
    const fetchMangaDetails = async () => {
      try {
        const mangaDetails = await fetchData(`${apiUrl}/manga/${mangaId}`);
        setManga(mangaDetails);
        setRating(mangaDetails.rating);

        if (user?.user_id) {
          const collectionStatus = await fetchData(
            `${apiUrl}/collection/${user.user_id}/${mangaId}`
          );
          setInCollection(collectionStatus.inCollection);
          setButtonText(
            collectionStatus.inCollection
              ? "Remove from Collection"
              : "Add to Collection"
          );
        }
        setLoading(false);
      } catch (error) {
        console.error("Error fetching manga details:", error);
        setError(error.message || "Failed to fetch manga details.");
        if (error.message && error.message.includes("not found")) {
          navigate("/404");
        }
      } finally {
        setLoading(false);
      }
    };

    fetchMangaDetails();
  }, [mangaId, user, apiUrl, navigate]);

  // Fetch volumes and in collection status
  useEffect(() => {
    const fetchVolumes = async () => {
      const url = user?.user_id
        ? `${apiUrl}/collection/manga/${mangaId}/volume/${user.user_id}`
        : `${apiUrl}/volume/manga/${mangaId}`;

      try {
        const volumes = await fetchData(url);
        if (volumes.length === 0) {
          setVolumeList([]);
          setError("");
        } else {
          setVolumeList(volumes);
        }
      } catch (error) {
        console.error("Error fetching volumes:", error);
        setError(error.message || "Failed to fetch volumes.");
      }
    };

    fetchVolumes();
  }, [mangaId, user, apiUrl]);

  // Fetch user rating
  useEffect(() => {
    const fetchUserRating = async () => {
      if (user?.user_id) {
        try {
          const userRating = await fetchData(
            `${apiUrl}/manga/${mangaId}/rating/${user.user_id}`
          );

          setUserRating(Number(userRating.rating));
        } catch (error) {
          console.error("Error fetching rating:", error);
          setError(error.message || "Failed to fetch rating.");
        }
      }
    };

    fetchUserRating();
  }, [mangaId, user, apiUrl]);

  // Handle collection click
  const handleCollect = async () => {
    if (!user) {
      navigate("/login");
      return;
    }

    try {
      const method = inCollection ? "DELETE" : "POST";

      if (method === "DELETE") {
        await updateVolumesCollectionStatus(
          apiUrl,
          mangaId,
          user.user_id,
          setVolumeList
        );
      }

      await updateMangaCollectionStatus(apiUrl, user.user_id, mangaId, method);

      setInCollection(!inCollection);
      setButtonText(
        inCollection ? "Add to Collection" : "Remove from Collection"
      );
    } catch (error) {
      console.error("Error updating collection:", error);
      setError(error.message || "Failed to update collection.");
    }
  };

  // Handle rating change
  const handleRatingChange = async (newValue) => {
    const method = newValue === null ? "DELETE" : "PUT";
    const url = `${apiUrl}/manga/${mangaId}/rating/${user.user_id}`;

    try {
      await updateRating(url, method, newValue);

      setUserRating(newValue === null ? null : newValue);
    } catch (error) {
      console.error(
        `${method === "DELETE" ? "Removing" : "Updating"} rating error:`,
        error
      );
      setError(
        error.message ||
          `Failed to ${method === "DELETE" ? "remove" : "update"} rating.`
      );
    }
  };

  // Handle delete manga click
  const handleDeleteManga = async () => {
    try {
      const options = {
        method: "DELETE",
      };

      await fetchData(`${apiUrl}/manga/${mangaId}`, options);

      setSuccess("Manga deleted successfully");
      setTimeout(() => {
        navigate(`/manga/browse`);
      }, 2000);
    } catch (error) {
      console.error("Error deleting manga: ", error.message);
      setError(error.message || "Failed to delete manga.");
    } finally {
      setIsModalOpen(false);
    }
  };

  // Handle open modal
  const handleOpenModal = () => {
    setIsModalOpen(true);
  };

  // Handle close modal
  const handleCloseModal = () => {
    setIsModalOpen(false);
  };

  // Handle volume click
  const handleVolumeClick = (manga_id, volume_id) => {
    navigate(`/manga/${manga_id}/volume/${volume_id}`);
  };

  // Handle image error
  const onImageError = (e) => {
    e.target.src =
      "https://mangaunlimitedimages.blob.core.windows.net/manga-covers/no-image-available.png";
  };

  return loading ? (
    <CircularProgress />
  ) : (
    <div className="manga-wrapper">
      {error && <div className="error">{error}</div>}
      {success && <div className="success">{success}</div>}
      {manga && (
        <>
          <div className="manga-header">
            <img
              className="manga-cover-image"
              onError={onImageError}
              src={manga?.cover_image}
              alt={manga?.title}
            />
            <div className="manga-info">
              <h1 className="manga-item-title">{manga.title}</h1>
              <p className="manga-item-author">
                <b>Author:</b> {manga.author}
              </p>
              <p className="manga-item-genres">
                <b>Genre:</b> {manga.genre}
              </p>
              <p className="manga-item-publish-date">
                <b>Published:</b> {formatDate(manga.publish_Date)}
              </p>
              <p className="manga-item-synopsis">
                <b>Synopsis:</b> {manga.synopsis}
              </p>
              <div className="manga-actions">
                <button
                  className={`collect-button ${
                    inCollection ? "collected" : "collect"
                  }`}
                  onClick={handleCollect}
                >
                  {buttonText}
                </button>
                {user?.isAdmin && (
                  <>
                    <button
                      className="add-new-volume"
                      onClick={() =>
                        navigate("/admin/volume/new", { state: { mangaId } })
                      }
                    >
                      Add New Volume
                    </button>
                    <button
                      className="edit-manga"
                      onClick={() => navigate(`/admin/manga/edit/${mangaId}`)}
                    >
                      Edit Manga
                    </button>
                    <button
                      className="delete-manga"
                      onClick={() => handleOpenModal()}
                    >
                      Delete Manga
                    </button>
                  </>
                )}
              </div>
            </div>
            <div className="manga-rating-wrapper">
              <h2>Rating</h2>
              <div className="manga-rating">
                <Rating
                  value={userRating}
                  onChange={(event, newValue) => handleRatingChange(newValue)}
                  disabled={!user}
                />
                <p>Average User Rating: {rating} / 5</p>
              </div>
            </div>
          </div>
          <div className="manga-volumes">
            <h2>Volumes</h2>
            <div className="volume-grid">
              {volumeList.length === 0 ? (
                <p>No volumes available for this manga.</p>
              ) : (
                <>
                  {volumeList.map((volume) => (
                    <div
                      key={volume.volume_id}
                      className="volume-item"
                      onClick={() =>
                        handleVolumeClick(mangaId, volume.volume_id)
                      }
                    >
                      <img
                        src={volume.cover_image}
                        onError={onImageError}
                        alt={volume.title}
                        className={`volume-cover ${
                          user
                            ? volume.isCollected
                              ? "in-collection"
                              : "not-in-collection"
                            : ""
                        }`}
                      />
                      <p className="volume-title">{volume.title}</p>
                    </div>
                  ))}
                </>
              )}
            </div>
          </div>
          <CommentSection
            apiUrl={apiUrl}
            entityId={mangaId}
            entityType="manga"
            user={user}
          />
        </>
      )}

      <MangaDeleteModal
        isOpen={isModalOpen}
        onConfirm={handleDeleteManga}
        onCancel={handleCloseModal}
      />
    </div>
  );
};

export default Manga;
