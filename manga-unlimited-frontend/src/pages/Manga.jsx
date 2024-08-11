import React, { useState, useEffect, useRef } from "react";
import { Rating } from "@mui/material";
import { useParams, useNavigate } from "react-router-dom";
import { format, parseISO } from "date-fns";
import { useAuth } from "../authContext";
import "../styles/Manga.css";

const Manga = () => {
  const apiUrl = import.meta.env.VITE_API_KEY;
  const { id } = useParams();
  const { user } = useAuth();
  const navigate = useNavigate();

  const [manga, setManga] = useState(null);
  const [rating, setRating] = useState(0);
  const [volumeList, setVolumeList] = useState([]);
  const [inCollection, setInCollection] = useState(false);
  const [buttonText, setButtonText] = useState("Collect");
  const [commentText, setCommentText] = useState("");
  const [comments, setComments] = useState([]);
  const [confirmDelete, setConfirmDelete] = useState(null);
  const [editingCommentId, setEditingCommentId] = useState(null);
  const [newCommentText, setNewCommentText] = useState("");
  const deleteRef = useRef();

  useEffect(() => {
    // Fetch manga details
    fetch(`${apiUrl}/manga/${id}`)
      .then((response) => response.json())
      .then((data) => setManga(data))
      .catch((error) => console.error("Error fetching manga:", error));

    // Check if manga is in user's collection
    if (user?.user_id) {
      fetch(`${apiUrl}/collection/${user.user_id}/${id}`)
        .then((response) => {
          if (response.ok) {
            setInCollection(true);
            setButtonText("Remove from Collection");
          } else if (response.status === 404) {
            setInCollection(false);
            setButtonText("Add to Collection");
          }
        })
        .catch((error) => console.error("Error checking collection:", error));
    }
  }, [id, user]);

  useEffect(() => {
    // Fetch manga volumes
    if (user?.user_id) {
      fetch(`${apiUrl}/collection/manga/${id}/volume/${user.user_id}`)
        .then((response) => response.json())
        .then((data) => setVolumeList(data))
        .catch((error) => console.error("Error fetching volumes:", error));
    }
  }, [id, user]);

  useEffect(() => {
    // Fetch comments for manga
    fetch(`${apiUrl}/manga/${id}/comments`)
      .then((response) => response.json())
      .then((data) => setComments(data))
      .catch((error) => console.error("Error fetching comments:", error));
  }, [id]);

  useEffect(() => {
    // Fetch user rating for manga
    if (user?.user_id) {
      fetch(`${apiUrl}/manga/${id}/rating/${user.user_id}`)
        .then((response) => response.json())
        .then((data) => setRating(Number(data.rating)))
        .catch((error) => console.error("Error fetching rating:", error));
    }
  }, [id, user]);

  const handleCollect = async () => {
    if (!user) {
      navigate("/login");
      return;
    }

    try {
      if (inCollection) {
        const response = await fetch(
          `${apiUrl}/collection/${user.user_id}/${id}`,
          {
            method: "DELETE",
          }
        );

        if (response.ok) {
          setInCollection(false);
          setButtonText("Add to Collection");
        } else {
          console.error("Failed to uncollect manga.");
        }
      } else {
        const response = await fetch(`${apiUrl}/collection`, {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            userId: user.user_id,
            mangaId: id,
          }),
        });

        if (response.ok) {
          setInCollection(true);
          setButtonText("Remove from Collection");
        } else {
          console.error("Failed to collect manga.");
        }
      }
    } catch (error) {
      console.error("Error handling collection:", error);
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
        const response = await fetch(`${apiUrl}/manga/${id}/comments`, {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({ user_id: user.user_id, comment: commentText }),
        });

        if (response.ok) {
          setCommentText("");
          const commentsResponse = await fetch(
            `${apiUrl}/manga/${id}/comments`
          );
          const data = await commentsResponse.json();
          setComments(data);
        } else {
          console.error("Failed to post comment.");
        }
      } catch (error) {
        console.error("Error posting comment:", error);
      }
    }
  };

  const handleEdit = (commentId, currentText) => {
    setEditingCommentId(commentId);
    setNewCommentText(currentText);
  };

  const handleConfirmEdit = (commentId) => {
    fetch(`${apiUrl}/manga/${id}/comment/${commentId}`, {
      method: "PUT",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ comment: newCommentText }),
    })
      .then((response) => response.json())
      .then((updatedComment) => {
        setComments((prevComments) =>
          prevComments.map((comment) =>
            comment.comment_id === commentId ? updatedComment : comment
          )
        );
        setEditingCommentId(null);
        setNewCommentText("");
      })
      .catch((error) => console.error("Error updating comment:", error));
  };

  const handleDeleteClick = (commentId) => {
    if (confirmDelete === commentId) {
      fetch(`${apiUrl}/manga/${id}/comment/${commentId}`, {
        method: "DELETE",
      })
        .then((response) => response.json())
        .then(() => {
          setComments((prevComments) =>
            prevComments.filter((comment) => comment.comment_id !== commentId)
          );
          setConfirmDelete(null);
        })
        .catch((error) => console.error("Error deleting comment:", error));
    } else {
      setConfirmDelete(commentId);
    }
  };

  const handleClickOutside = (event) => {
    if (deleteRef.current && !deleteRef.current.contains(event.target)) {
      setConfirmDelete(null);
    }
  };

  useEffect(() => {
    document.addEventListener("mousedown", handleClickOutside);
    return () => document.removeEventListener("mousedown", handleClickOutside);
  }, []);

  const handleRatingChange = (newValue) => {
    setRating(newValue);

    fetch(`${apiUrl}/manga/${id}/rating/${user.user_id}`, {
      method: "PUT",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ rating: newValue }),
    })
      .then((response) => response.json())
      .catch((error) => console.error("Error updating rating:", error));
  };

  const formatDate = (dateString) =>
    format(parseISO(dateString), "MMMM do, yyyy");

  const handleVolumeClick = (volume_id) => {
    navigate(`/manga/${id}/volume/${volume_id}`);
  };

  if (!manga) return <div>Loading...</div>;

  return (
    <div className="manga-wrapper">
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
          <button
            className={`collect-button ${
              inCollection ? "collected" : "collect"
            }`}
            onClick={handleCollect}
          >
            {buttonText}
          </button>
        </div>
        {user && (
          <div className="manga-rating">
            <h2>Rating</h2>
            <Rating
              value={rating}
              onChange={(event, newValue) => handleRatingChange(newValue)}
            />
          </div>
        )}
      </div>
      <div className="manga-volumes">
        <h2>Volumes</h2>
        <div className="volume-grid">
          {volumeList.map((volume) => (
            <div
              key={volume.volume_id}
              className="volume-item"
              onClick={() => handleVolumeClick(volume.volume_id)}
            >
              <img
                src={volume.cover_image}
                alt={volume.title}
                className={`volume-cover ${
                  volume.isCollected ? "in-collection" : "not-in-collection"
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
              onChange={(e) => setCommentText(e.target.value)}
              placeholder="Write a comment..."
              rows="4"
              className="comment-input"
            />
            <button type="submit" className="comment-submit-button">
              {user ? "Post Comment" : "Login to post comment"}
            </button>
          </form>
          <div className="comments-list">
            {comments.map((comment) => (
              <div key={comment.comment_id} className="comment-item">
                <p>
                  <strong>{comment.username}</strong>{" "}
                  <em>{formatDate(comment.date)}</em>
                </p>
                {editingCommentId === comment.comment_id ? (
                  <div>
                    <textarea
                      value={newCommentText}
                      onChange={(e) => setNewCommentText(e.target.value)}
                      rows="3"
                    />
                    <button
                      onClick={() => handleConfirmEdit(comment.comment_id)}
                    >
                      Save
                    </button>
                    <button onClick={() => setEditingCommentId(null)}>
                      Cancel
                    </button>
                  </div>
                ) : (
                  <p>{comment.comment}</p>
                )}
                {user?.user_id === comment.user_id && (
                  <div className="comment-actions">
                    <button
                      onClick={() =>
                        handleEdit(comment.comment_id, comment.comment)
                      }
                    >
                      Edit
                    </button>
                    <button
                      onClick={() => handleDeleteClick(comment.comment_id)}
                    >
                      {confirmDelete === comment.comment_id
                        ? "Confirm Delete"
                        : "Delete"}
                    </button>
                    {confirmDelete === comment.comment_id && (
                      <div ref={deleteRef} className="confirm-delete-modal">
                        <p>Are you sure you want to delete this comment?</p>
                        <button
                          onClick={() => handleDeleteClick(comment.comment_id)}
                        >
                          Yes
                        </button>
                        <button onClick={() => setConfirmDelete(null)}>
                          No
                        </button>
                      </div>
                    )}
                  </div>
                )}
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
};

export default Manga;
