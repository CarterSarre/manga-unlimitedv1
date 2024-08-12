import React, { useState, useEffect, useRef } from "react";
import { Rating } from "@mui/material";
import { useParams, useNavigate, Link } from "react-router-dom";
import { formatDate } from "../utils/formatDate";
import { useAuth } from "../authContext";
import "../styles/Manga.css";

const Manga = () => {
  const apiUrl = import.meta.env.VITE_API_KEY;
  const { id } = useParams();
  const { user } = useAuth();
  const navigate = useNavigate();

  const [manga, setManga] = useState(null);
  const [userRating, setUserRating] = useState(0);
  const [rating, setRating] = useState(0);
  const [volumeList, setVolumeList] = useState([]);
  const [inCollection, setInCollection] = useState(false);
  const [buttonText, setButtonText] = useState("Login to add to collection");
  const [commentText, setCommentText] = useState("");
  const [comments, setComments] = useState([]);
  const [confirmDelete, setConfirmDelete] = useState(null);
  const [editingCommentId, setEditingCommentId] = useState(null);
  const [editedComment, setEditedComment] = useState("");
  const [error, setError] = useState("");
  const deleteRef = useRef(null);

  useEffect(() => {
    const fetchMangaDetails = async () => {
      try {
        // Fetch manga details
        const responseManga = await fetch(`${apiUrl}/manga/${id}`);
        if (!responseManga.ok) {
          const errorData = await responseManga.json();
          throw new Error(errorData.error || "Failed to fetch manga details.");
        }
        const dataManga = await responseManga.json();
        setManga(dataManga);
        setRating(dataManga.rating);

        if (user?.user_id) {
          const responseCollection = await fetch(
            `${apiUrl}/collection/${user.user_id}/${id}`
          );
          if (!responseCollection.ok) {
            throw new Error("Error checking collection.");
          }
          const dataCollection = await responseCollection.json();
          setInCollection(dataCollection.inCollection);
          setButtonText(
            dataCollection.inCollection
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
    const fetchVolumes = async () => {
      const url = user?.user_id
        ? `${apiUrl}/collection/manga/${id}/volume/${user.user_id}`
        : `${apiUrl}/volume/manga/${id}`;

      try {
        const responseVolumes = await fetch(url);

        if (!responseVolumes.ok) {
          throw new Error(
            `Failed to fetch volumes. Status: ${responseVolumes.status}`
          );
        }

        const dataVolumes = await responseVolumes.json();
        setVolumeList(dataVolumes);
      } catch (error) {
        console.error("Error fetching volumes:", error);
      }
    };

    fetchVolumes();
  }, [id, user]);

  useEffect(() => {
    const fetchComments = async () => {
      try {
        const responseComments = await fetch(`${apiUrl}/manga/${id}/comments`);
        if (!responseComments.ok) {
          const errorData = await responseComments.json();
          throw new Error(errorData.error || "Failed to fetch comments.");
        }
        const dataComments = await responseComments.json();
        setComments(dataComments);
      } catch (error) {
        console.error("Error fetching comments:", error);
        setError(error.message || "Failed to fetch comments.");
      }
    };

    fetchComments();
  }, [id]);

  useEffect(() => {
    const fetchUserRating = async () => {
      if (user?.user_id) {
        try {
          const responseRating = await fetch(
            `${apiUrl}/manga/${id}/rating/${user.user_id}`
          );

          if (!responseRating.ok) {
            const errorData = await responseRating.json();
            throw new Error(errorData.error || "Failed to fetch user rating.");
          }

          const dataRating = await responseRating.json();
          setUserRating(Number(dataRating.rating));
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

      // If uncollecting the manga, also uncollect all associated volumes
      if (method === "DELETE") {
        // Call the endpoint to remove all collected volumes for the manga
        const removeVolumesResponse = await fetch(
          `${apiUrl}/collection/manga/${id}/user/${user.user_id}/volumes`,
          { method: "DELETE" }
        );

        if (!removeVolumesResponse.ok) {
          const errorData = await removeVolumesResponse.json();
          throw new Error(errorData.error || "Failed to remove volumes.");
        }

        setVolumeList((volumes) =>
          volumes.map((volume) => ({
            ...volume,
            isCollected: false,
          }))
        );
      }

      // Update the manga collection status
      const response = await fetch(
        `${apiUrl}/collection/${user.user_id}/${id}`,
        { method }
      );

      if (!response.ok) {
        const errorData = await response.json();
        throw new Error(errorData.error || "Failed to update collection.");
      }

      setInCollection(!inCollection);
      setButtonText(
        inCollection ? "Add to Collection" : "Remove from Collection"
      );
    } catch (error) {
      console.error("Error updating collection:", error);
      setError(error.message || "Failed to update collection.");
    }
  };

  const handleCommentSubmit = async (e) => {
    e.preventDefault();

    if (!user) {
      navigate("/login");
      return;
    }

    if (commentText.trim()) {
      try {
        // Post the new comment
        const response = await fetch(`${apiUrl}/manga/${id}/comments`, {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({ user_id: user.user_id, comment: commentText }),
        });

        if (!response.ok) {
          const errorData = await response.json();
          throw new Error(errorData.error || "Failed to post comment.");
        }

        setCommentText("");

        const commentsResponse = await fetch(`${apiUrl}/manga/${id}/comments`);
        if (!commentsResponse.ok) {
          const errorData = await commentsResponse.json();
          throw new Error(
            errorData.error || "Failed to fetch updated comments."
          );
        }

        const data = await commentsResponse.json();
        setComments(data);
      } catch (error) {
        console.error("Error posting comment:", error);
        setError(error.message || "Failed to post comment.");
      }
    }
  };

  const handleSaveEdit = async (commentId, updatedComment) => {
    try {
      const response = await fetch(
        `${apiUrl}/manga/${id}/comment/${commentId}`,
        {
          method: "PUT",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({ comment: updatedComment }),
        }
      );

      if (!response.ok) {
        const errorData = await response.json();
        throw new Error(errorData.error || "Error saving comment edit.");
      }

      const updatedCommentData = await response.json();
      setComments((prevComments) =>
        prevComments.map((c) =>
          c.comment_id === commentId ? { ...c, ...updatedCommentData } : c
        )
      );
    } catch (error) {
      console.error("Error saving comment edit:", error);
      setError(error.message || "Failed to save comment edit.");
    }
  };

  const handleConfirmDeleteClick = async (commentId) => {
    if (confirmDelete === commentId) {
      try {
        const response = await fetch(
          `${apiUrl}/manga/${id}/comment/${commentId}`,
          { method: "DELETE" }
        );

        if (response.ok) {
          setComments((prevComments) =>
            prevComments.filter((comment) => comment.comment_id !== commentId)
          );
          setConfirmDelete(null);
        } else {
          const errorData = await response.json();
          console.error(
            "Failed to delete comment:",
            errorData.error || "Unknown error"
          );
        }
      } catch (error) {
        console.error("Error deleting comment:", error);
        setError("An error occurred while trying to delete the comment.");
      }
    } else {
      setConfirmDelete(commentId);
    }
  };

  const handleRatingChange = async (newValue) => {
    const method = newValue === null ? "DELETE" : "PUT";
    const body =
      newValue === null ? null : JSON.stringify({ rating: newValue });
    const url = `${apiUrl}/manga/${id}/rating/${user.user_id}`;

    try {
      const response = await fetch(url, {
        method,
        headers:
          newValue !== null
            ? { "Content-Type": "application/json" }
            : undefined,
        body,
      });

      if (!response.ok) {
        const errorData = await response.json();
        throw new Error(
          errorData.error ||
            (method === "DELETE"
              ? "Error removing rating."
              : "Error updating rating.")
        );
      }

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

  const handleEditClick = (comment) => {
    setConfirmDelete(null);
    setEditingCommentId(comment.comment_id);
    setEditedComment(comment.comment);
  };

  const handleCancelEditClick = (comment) => {
    setEditingCommentId(null);
    setEditedComment(comment.comment);
  };

  const handleSaveClick = (comment) => {
    if (editedComment.trim() === "") {
      setError("Comment cannot be empty!");
      return;
    }

    setError("");

    if (editedComment !== comment.comment) {
      handleSaveEdit(comment.comment_id, editedComment);
    }

    setEditingCommentId(null);
  };

  const handleDeleteClick = (commentId) => {
    if (confirmDelete === commentId) {
      handleConfirmDeleteClick(commentId);
      setConfirmDelete(null);
    } else {
      setEditingCommentId(null);
      setConfirmDelete(commentId);
    }
  };

  const handleCancelDeleteClick = () => {
    setConfirmDelete(null);
  };

  const handleVolumeClick = (manga_id, volume_id) => {
    navigate(`/manga/${manga_id}/volume/${volume_id}`);
  };

  if (!manga) return <div>Loading...</div>;

  return (
    <div className="manga-wrapper">
      {error && <div className="error">{error}</div>}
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
            {user && user.isAdmin && (
              <button
                className="add-new-volume"
                onClick={() => navigate("/add-new-volume")}
              >
                Add New Volume
              </button>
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
      <div className="manga-comments-wrapper">
        <h2>Comments</h2>
        <div className="comments-wrapper">
          <form onSubmit={handleCommentSubmit}>
            <textarea
              value={commentText}
              onChange={(e) => {
                if (e.target.value.length <= 255) {
                  setCommentText(e.target.value);
                }
              }}
              placeholder="Write a comment..."
              rows="4"
              className="comment-input"
              maxLength={255}
            />
            <button type="submit" className="comment-submit-button">
              {user ? "Post Comment" : "Login to post comment"}
            </button>
          </form>
          <div className="comments-list">
            {comments.map((comment, index) => (
              <div key={index} className="comment-item">
                <div className="comment-header">
                  <strong>
                    {comment.User.username}
                    {comment.User.isAdmin && (
                      <span className="admin-label"> (Admin) </span>
                    )}
                    :{" "}
                    {editingCommentId === comment.comment_id ? (
                      <>
                        <textarea
                          type="text"
                          value={editedComment}
                          onChange={(e) => {
                            if (e.target.value.length <= 255) {
                              setEditedComment(e.target.value);
                              setError("");
                            }
                          }}
                          rows="4"
                          className="comment-input"
                          maxLength={255}
                        />
                        {error && <p className="error">{error}</p>}
                      </>
                    ) : (
                      <strong>{comment.comment}</strong>
                    )}
                  </strong>
                  <span className="comment-date">
                    {new Date(comment.date_posted).toLocaleString("en-US", {
                      year: "numeric",
                      month: "short",
                      day: "numeric",
                      hour: "numeric",
                      minute: "numeric",
                      hour12: true,
                    })}
                  </span>
                </div>
                {(user && user.isAdmin) ||
                (user && user.user_id == comment.user_id) ? (
                  <div className="comment-actions" ref={deleteRef}>
                    {editingCommentId === comment.comment_id ? (
                      <>
                        <button onClick={() => handleSaveClick(comment)}>
                          Save
                        </button>
                        <button onClick={() => handleCancelEditClick(comment)}>
                          Cancel
                        </button>
                      </>
                    ) : (
                      <button onClick={() => handleEditClick(comment)}>
                        Edit
                      </button>
                    )}
                    {confirmDelete === comment.comment_id ? (
                      <>
                        <button
                          onClick={() => handleDeleteClick(comment.comment_id)}
                          className="delete"
                        >
                          Confirm Delete
                        </button>
                        <button
                          onClick={handleCancelDeleteClick}
                          className="cancel-delete"
                        >
                          Cancel
                        </button>
                      </>
                    ) : (
                      <button
                        onClick={() => handleDeleteClick(comment.comment_id)}
                        className="delete"
                      >
                        Delete
                      </button>
                    )}
                  </div>
                ) : null}
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
};

export default Manga;
