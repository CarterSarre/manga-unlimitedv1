import React, { useState, useRef, useEffect } from "react";
import "./styles/global.css";
import { BrowserRouter as Router, Route, Routes } from "react-router-dom";
import Navbar from "./components/Navbar";
import Home from "./pages/Home";
import Register from "./components/Register";
import ForgotPassword from "./components/ForgotPassword";
import Browse from "./pages/Browse";
import Forum from "./pages/Forum";
import CreateForumPost from "./pages/CreateForumPost";
import ForumPost from "./pages/ForumPost";
import Collection from "./pages/Collection";
import Manga from "./pages/Manga";
import Volume from "./pages/Volume";
import Profile from "./pages/Profile";
import EditFeaturedManga from "./pages/EditFeaturedManga";
import AddNewManga from "./pages/AddNewManga";
import AddNewVolume from "./pages/AddNewVolume";
import Login from "./components/Login";

const App = () => {
  const [isModalVisible, setIsModalVisible] = useState(false);

  const toggleModal = () => {
    setIsModalVisible((wasModalVisible) => !wasModalVisible);
  };

  return (
    <Router>
      <Navbar />
      <Routes>
        <Route path="/home" element={<Home />} />
        <Route path="/login" element={<Login />} />
        <Route path="/register" element={<Register />} />
        <Route path="/forgot-password" element={<ForgotPassword />} />
        <Route path="/browse" element={<Browse />} />
        <Route path="/forum" element={<Forum />} />
        <Route path="/create-forum-post" element={<CreateForumPost />} />
        <Route path="/forum-post/:id" element={<ForumPost />} />
        <Route path="/collection/:id" element={<Collection />} />
        <Route path="/manga/:id" element={<Manga />} />
        <Route path="/volume/:id" element={<Volume />} />
        <Route path="/profile" element={<Profile />} />
        <Route path="/edit-featured-manga" element={<EditFeaturedManga />} />
        <Route path="/add-new-manga" element={<AddNewManga />} />
        <Route path="/add-new-volume" element={<AddNewVolume />} />
      </Routes>
    </Router>
  );
};

export default App;
