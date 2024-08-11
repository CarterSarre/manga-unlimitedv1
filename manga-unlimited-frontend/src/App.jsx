import React from "react";
import "./styles/Global.css";
import { Route, Routes } from "react-router-dom";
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
import ResetPassword from "./components/ResetPassword";
import NotFound from "./components/NotFound";
import PrivateRoute from "./components/PrivateRoute";
import AdminRoute from "./components/AdminRoute";
import NotAuthorized from "./components/NotAuthorized";

const App = () => {
  return (
    <>
      <Navbar />
      <Routes>
        <Route path="/" element={<Home />} />
        <Route path="/home" element={<Home />} />
        <Route path="/login" element={<Login />} />
        <Route path="/register" element={<Register />} />
        <Route path="/forgot-password" element={<ForgotPassword />} />
        <Route path="/reset-password/:token" element={<ResetPassword />} />
        <Route path="/browse" element={<Browse />} />
        <Route path="/forum" element={<Forum />} />
        <Route path="/create-forum-post" element={<CreateForumPost />} />
        <Route path="/forum-post/:id" element={<ForumPost />} />
        <Route
          path="/collection"
          element={
            <PrivateRoute>
              <Collection />
            </PrivateRoute>
          }
        />
        <Route path="/manga/:id" element={<Manga />} />
        <Route path="/manga/:id/volume/:id" element={<Volume />} />
        <Route path="/profile" element={<Profile />} />
        <Route
          path="/edit-featured-manga"
          element={
            <AdminRoute>
              <EditFeaturedManga />
            </AdminRoute>
          }
        />
        <Route
          path="/add-new-manga"
          element={
            <AdminRoute>
              <AddNewManga />
            </AdminRoute>
          }
        />
        <Route
          path="/add-new-volume"
          element={
            <AdminRoute>
              <AddNewVolume />
            </AdminRoute>
          }
        />
        <Route path="/not-authorized" element={<NotAuthorized />} />
        <Route path="*" element={<NotFound />} />
      </Routes>
    </>
  );
};

export default App;
