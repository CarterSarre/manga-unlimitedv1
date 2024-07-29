// src/components/CustomModal.js
import React from "react";
import "../styles/modal.css";

function CustomModal({ isOpen, onRequestClose, title, children }) {
  if (!isOpen) return null;

  return (
    <div className="modal-overlay" onClick={onRequestClose}>
      <div className="modal-content" onClick={(e) => e.stopPropagation()}>
        <div className="modal-header">
          {title}
          <span className="modal-close" onClick={onRequestClose}>
            &times;
          </span>
        </div>
        <div className="modal-body">{children}</div>
        <div className="modal-footer">
          <button onClick={onRequestClose}>Close</button>
        </div>
      </div>
    </div>
  );
}

export default CustomModal;
