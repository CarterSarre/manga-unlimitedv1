import PropTypes from "prop-types";
import "./Modal.css";

/**
 * Forum Post Delete Modal Component
 * @returns {JSX.Element} Forum Post Delete Modal Component
 */
const ForumPostDeleteModal = ({ isOpen, onConfirm, onCancel }) => {
  if (!isOpen) return null;

  return (
    <div className="confirmation-modal-overlay">
      <div className="confirmation-modal">
        <h2>Confirm Deletion</h2>
        <p>
          Are you sure you want to delete this forum post? This action cannot be
          undone.
        </p>
        <div className="confirmation-modal-buttons">
          <button className="delete" onClick={onConfirm}>
            Delete
          </button>
          <button onClick={onCancel}>Cancel</button>
        </div>
      </div>
    </div>
  );
};

export default ForumPostDeleteModal;

ForumPostDeleteModal.propTypes = {
  isOpen: PropTypes.bool.isRequired,
  onConfirm: PropTypes.func.isRequired,
  onCancel: PropTypes.func.isRequired,
};
