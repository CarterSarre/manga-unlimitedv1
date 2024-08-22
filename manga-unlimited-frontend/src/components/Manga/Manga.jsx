import React, { useState, useEffect, useRef } from "react";
import { updateRating } from "../../utils/ratingUtils";
import { fetchData } from "../../utils/apiUtils";
import {
  updateVolumesCollectionStatus,
  updateMangaCollectionStatus,
} from "../../utils/collectionUtils";
import { Rating } from "@mui/material";
import { useParams, useNavigate } from "react-router-dom";
import { formatDate } from "../../utils/formatDate";
import { useAuth } from "../../authContext";
import "./Manga.css";
import MangaDeleteModal from "../../modals/MangaDeleteModal";
import CommentSection from "../CommentSection/CommentSection";

const Manga = () => {
  const apiUrl = import.meta.env.VITE_API_KEY;
  const { id } = useParams();
  const { user } = useAuth();
  const navigate = useNavigate();

  const [isModalOpen, setIsModalOpen] = useState(false);
  const [manga, setManga] = useState(null);
  const [userRating, setUserRating] = useState(0);
  const [rating, setRating] = useState(0);
  const [volumeList, setVolumeList] = useState([]);
  const [inCollection, setInCollection] = useState(false);
  const [buttonText, setButtonText] = useState("Login to add to collection");
  const [success, setSuccess] = useState("");
  const [error, setError] = useState("");

  useEffect(() => {
    const fetchMangaDetails = async () => {
      try {
        // Fetch manga details
        const mangaDetails = await fetchData(`${apiUrl}/manga/${id}`);
        setManga(mangaDetails);
        setRating(mangaDetails.rating);

        // Checks if manga is in collection
        if (user?.user_id) {
          const collectionStatus = await fetchData(
            `${apiUrl}/collection/${user.user_id}/${id}`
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

    fetchMangaDetails();
  }, [id, user]);

  useEffect(() => {
    // Gets all manga volumes
    const fetchVolumes = async () => {
      const url = user?.user_id
        ? `${apiUrl}/collection/manga/${id}/volume/${user.user_id}`
        : `${apiUrl}/volume/manga/${id}`;

      try {
        const volumes = await fetchData(url);
        setVolumeList(volumes);
      } catch (error) {
        console.error("Error fetching volumes:", error);
      }
    };

    fetchVolumes();
  }, [id, user]);

  useEffect(() => {
    // Gets user manga rating
    const fetchUserRating = async () => {
      if (user?.user_id) {
        try {
          const userRating = await fetchData(
            `${apiUrl}/manga/${id}/rating/${user.user_id}`
          );

          setUserRating(Number(userRating.rating));
        } catch (error) {
          console.error("Error fetching rating:", error);
          setError(error.message || "Failed to fetch rating.");
        }
      }
    };

    fetchUserRating();
  }, [id, user]);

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
          id,
          user.user_id,
          setVolumeList
        );
      }

      await updateMangaCollectionStatus(apiUrl, user.user_id, id, method);

      setInCollection(!inCollection);
      setButtonText(
        inCollection ? "Add to Collection" : "Remove from Collection"
      );
    } catch (error) {
      console.error("Error updating collection:", error);
      setError(error.message || "Failed to update collection.");
    }
  };

  const handleRatingChange = async (newValue) => {
    const method = newValue === null ? "DELETE" : "PUT";
    const url = `${apiUrl}/manga/${id}/rating/${user.user_id}`;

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

  const handleDeleteManga = async () => {
    try {
      const options = {
        method: "DELETE",
      };

      await fetchData(`${apiUrl}/manga/${id}`, options);

      setSuccess("Manga deleted successfully");
      setTimeout(() => {
        navigate(`/browse`);
      }, 2000);
    } catch (error) {
      console.error("Error deleting manga: ", error.message);
      setError(error.message || "Failed to delete manga.");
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

  const handleVolumeClick = (manga_id, volume_id) => {
    navigate(`/manga/${manga_id}/volume/${volume_id}`);
  };

  if (!manga) return <div>Loading...</div>;

  return (
    <div className="manga-wrapper">
      {error && <div className="error">{error}</div>}
      {success && <div className="success">{success}</div>}
      <div className="manga-header">
        <img
          className="manga-cover-image"
          src={manga.cover_image}
          alt={manga.title}
        />
        <div className="manga-info">
          <h1>{manga.title}</h1>
          <p>
            <b>Author:</b> {manga.author}
          </p>
          <p>
            <b>Genre:</b> {manga.genre}
          </p>
          <p>
            <b>Published:</b> {formatDate(manga.publish_Date)}
          </p>
          <p>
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
                  onClick={() => navigate("/add-new-volume", { state: { id } })}
                >
                  Add New Volume
                </button>
                <button
                  className="edit-manga"
                  onClick={() => navigate(`/edit-manga/${id}`)}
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
          {volumeList.map((volume) => (
            <div
              key={volume.volume_id}
              className="volume-item"
              onClick={() => handleVolumeClick(id, volume.volume_id)}
            >
              <img
                src={volume.cover_image}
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
        </div>
      </div>
      <CommentSection
        apiUrl={apiUrl}
        entityId={id}
        entityType="manga"
        user={user}
      />

      <MangaDeleteModal
        isOpen={isModalOpen}
        onConfirm={handleDeleteManga}
        onCancel={handleCloseModal}
      />
    </div>
  );
};

export default Manga;
