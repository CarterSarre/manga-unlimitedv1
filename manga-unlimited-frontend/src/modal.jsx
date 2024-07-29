import React from "react";
import ReactModal from "react-modal";
import "./styles/modal.css";

const Modal = ({ isOpen, onRequestClose, children }) => {
  return (
    <ReactModal
      isOpen={isOpen}
      onRequestClose={onRequestClose}
      className="modal"
      overlayClassName="modal-overlay"
      ariaHideApp={false}
    >
      {children}
    </ReactModal>
  );
};

export default Modal;
