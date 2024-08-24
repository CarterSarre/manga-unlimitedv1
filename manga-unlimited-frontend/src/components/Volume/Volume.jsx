import React, { useState, useEffect } from "react";
import { Rating } from "@mui/material";
import { fetchData } from "../../utils/apiUtils";
import { updateRating } from "../../utils/ratingUtils";
import { useParams, useNavigate } from "react-router-dom";
import { formatDate } from "../../utils/formatDate";
import { useAuth } from "../../authContext";
import CommentSection from "../CommentSection/CommentSection";
import "./Volume.css";
import VolumeDeleteModal from "../../modals/VolumeDeleteModal";

const Volume = () => {
  const apiUrl = import.meta.env.VITE_API_KEY;
  const { volumeId } = useParams();
  const { user } = useAuth();
  const navigate = useNavigate();

  const [isModalOpen, setIsModalOpen] = useState(false);
  const [volume, setVolume] = useState(null);
  const [userRating, setUserRating] = useState(0);
  const [rating, setRating] = useState(0);
  const [inCollection, setInCollection] = useState(false);
  const [buttonText, setButtonText] = useState("Login to add to collection");
  const [status, setStatus] = useState("");
  const [isDisabled, setIsDisabled] = useState(true);
  const [error, setError] = useState("");
  const [success, setSuccess] = useState("");

  useEffect(() => {
    const fetchVolumeDetails = async () => {
      try {
        // Fetch volume details
        const volumeDetails = await fetchData(`${apiUrl}/volume/${volumeId}`);
        setVolume(volumeDetails);
        setRating(volumeDetails.rating);

        if (user?.user_id) {
          const collectionStatus = await fetchData(
            `${apiUrl}/collection/volume/${user.user_id}/${volumeDetails.volume_id}`
          );
          setInCollection(collectionStatus.inCollection);
          setButtonText(
            collectionStatus.inCollection
              ? "Remove from Collection"
              : "Add to Collection"
          );
        }
      } catch (error) {
        console.error("Error fetching data:", error);
        setError(error.message || "Failed to fetch data.");
      }
    };

    fetchVolumeDetails();
  }, [volumeId, user]);

  useEffect(() => {
    const fetchStatus = async () => {
      if (user && volume) {
        const status = await fetchData(
          `${apiUrl}/collection/${user.user_id}/${volumeId}/status`
        );

        if (status.inCollection) {
          setStatus(status.status);
          setIsDisabled(false);
        } else {
          setIsDisabled(true);
        }
      }
    };

    fetchStatus();
  }, [user, volume]);

  useEffect(() => {
    const fetchUserRating = async () => {
      if (user?.user_id) {
        try {
          const userRating = await fetchData(
            `${apiUrl}/volume/${volumeId}/rating/${user.user_id}`
          );
          setUserRating(Number(userRating.rating));
        } catch (error) {
          console.error("Error fetching rating:", error);
          setError(error.message || "Failed to fetch rating.");
        }
      }
    };

    fetchUserRating();
  }, [volumeId, user]);

  const handleCollect = async () => {
    if (!user) {
      navigate("/login");
      return;
    }

    try {
      // Fetch the volume details
      const volumeDetails = await fetchData(`${apiUrl}/volume/${volumeId}`);
      const mangaId = volumeDetails.manga_id;

      // Check if the manga is already in the user's collection
      const mangaCollectionStatus = await fetchData(
        `${apiUrl}/collection/${user.user_id}/${mangaId}`
      );
      const isMangaCollected = mangaCollectionStatus.inCollection === true;

      // Collect the manga if it is not already collected
      if (!isMangaCollected) {
        await fetchData(`${apiUrl}/collection/${user.user_id}/${mangaId}`, {
          method: "POST",
        });
      }

      const method = inCollection ? "DELETE" : "POST";
      await fetchData(
        `${apiUrl}/collection/volume/${user.user_id}/${volumeId}`,
        {
          method,
        }
      );

      setInCollection(!inCollection);
      setButtonText(
        inCollection ? "Add to Collection" : "Remove from Collection"
      );
      setIsDisabled(inCollection ? true : false);
      setStatus(inCollection ? "" : status);
    } catch (error) {
      console.error("Error updating collection:", error);
      setError(error.message || "Failed to update collection.");
    }
  };

  const handleRatingChange = async (newValue) => {
    const method = newValue === null ? "DELETE" : "PUT";
    const url = `${apiUrl}/volume/${volumeId}/rating/${user.user_id}`;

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

  const handleStatusChange = async (event) => {
    const newStatus = event.target.value;
    setStatus(newStatus);

    try {
      await fetchData(
        `${apiUrl}/collection/${user.user_id}/${volume.volume_id}/status`,
        {
          method: "PUT",
          headers: {
            "Content-Type": "application/json",
          },
          body: JSON.stringify({ status: newStatus }),
        }
      );
    } catch (error) {
      console.error("Error updating status:", error.message);
    }
  };

  const handleDeleteVolume = async () => {
    try {
      const options = {
        method: "DELETE",
      };

      await fetchData(`${apiUrl}/volume/${volumeId}`, options);

      setSuccess("Volume deleted successfully");
      setTimeout(() => {
        navigate(`/manga/${volume.manga_id}`);
      }, 2000);
    } catch (error) {
      console.error("Error deleting volume: ", error.message);
      setError(error.message || "Failed to delete volume.");
    } finally {
      setIsModalOpen(false);
    }
  };

  const handleOpenModal = () => {
    setIsModalOpen(true);
  };

  const handleCloseModal = () => {
    setIsModalOpen(false);
  };

  if (!volume) return <div>Loading...</div>;

  return (
    <div className="volume-wrapper">
      {error && <div className="error">{error}</div>}
      {success && <div className="success">{success}</div>}

      <div className="volume-header">
        <img
          className="volume-cover"
          src={volume.cover_image}
          alt={volume.title}
        />
        <div className="volume-info">
          <h1>{volume.title}</h1>
          <p>
            <b>Author:</b> {volume.author}
          </p>
          <p>
            <b>Genre:</b> {volume.genre}
          </p>
          <p>
            <b>Published:</b> {formatDate(volume.publish_Date)}
          </p>
          <p>
            <b>Synopsis:</b> {volume.synopsis}
          </p>
          <div className="volume-actions">
            <button
              className={`collect-button ${
                inCollection ? "collected" : "collect"
              }`}
              onClick={handleCollect}
            >
              {buttonText}
            </button>
            <select
              value={status}
              onChange={handleStatusChange}
              disabled={isDisabled}
              className={`status-dropdown ${isDisabled ? "disabled" : ""}`}
            >
              <option value="" disabled>
                Select Status
              </option>
              <option value="reading">Reading</option>
              <option value="read">Read</option>
              <option value="plan to read">Plan to Read</option>
            </select>
            {user?.isAdmin && (
              <>
                <button
                  className="edit-manga"
                  onClick={() => navigate(`/admin/volume/edit/${volumeId}`)}
                >
                  Edit Volume
                </button>
                <button
                  className="delete-volume"
                  onClick={() => handleOpenModal()}
                >
                  Delete Volume
                </button>
              </>
            )}
            <button
              className="add-new-volume"
              onClick={() => navigate(`/manga/${volume.manga_id}`)}
            >
              Back to Manga
            </button>
          </div>
        </div>

        <div className="volume-rating-wrapper">
          <h2>Rating</h2>
          <div className="volume-rating">
            <Rating
              value={userRating}
              onChange={(event, newValue) => handleRatingChange(newValue)}
              disabled={!user}
            />
            <p>Average User Rating: {rating} / 5</p>
          </div>
        </div>
      </div>

      <CommentSection
        apiUrl={apiUrl}
        entityId={volumeId}
        entityType="volume"
        user={user}
      />
      <VolumeDeleteModal
        isOpen={isModalOpen}
        onConfirm={handleDeleteVolume}
        onCancel={handleCloseModal}
      />
    </div>
  );
};

export default Volume;
