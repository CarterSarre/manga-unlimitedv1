import PropTypes from "prop-types";
import "./Modal.css";

/**
 * Volume Delete Modal Component
 * @returns {JSX.Element} Volume Delete Modal Component
 */
const VolumeDeleteModal = ({ isOpen, onConfirm, onCancel }) => {
  if (!isOpen) return null;

  return (
    <div className="confirmation-modal-overlay">
      <div className="confirmation-modal">
        <h2>Confirm Deletion</h2>
        <p>
          Are you sure you want to delete this volume? This action cannot be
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

export default VolumeDeleteModal;

VolumeDeleteModal.propTypes = {
  isOpen: PropTypes.bool.isRequired,
  onConfirm: PropTypes.func.isRequired,
  onCancel: PropTypes.func.isRequired,
};
