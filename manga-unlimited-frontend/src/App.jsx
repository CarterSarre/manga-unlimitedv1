import React from "react";
import "./Global.css";
import { Route, Routes } from "react-router-dom";
import Navbar from "./components/Navbar/Navbar";
import Home from "./components/Home/Home";
import Register from "./components/Authentication/Register";
import ForgotPassword from "./components/Authentication/ForgotPassword";
import Browse from "./components/Browse/Browse";
import Forum from "./components/Forum/Forum";
import CreateForumPost from "./components/Forum/CreateForumPost";
import ForumPost from "./components/Forum/ForumPost";
import Collection from "./components/Collection/Collection";
import Manga from "./components/Manga/Manga";
import Volume from "./components/Volume/Volume";
import Profile from "./components/Profile/Profile";
import EditFeaturedManga from "./components/Manga/EditFeaturedManga";
import AddNewManga from "./components/Manga/AddNewManga";
import AddNewVolume from "./components/Volume/AddNewVolume";
import Login from "./components/Authentication/Login";
import ResetPassword from "./components/Authentication/ResetPassword";
import NotFound from "./components/ErrorPages/NotFound";
import PrivateRoute from "./components/PrivateRoute";
import AdminRoute from "./components/AdminRoute";
import NotAuthorized from "./components/ErrorPages/NotAuthorized";
import EditManga from "./components/Manga/EditManga";
import EditVolume from "./components/Volume/EditVolume";
import EditForumPost from "./components/Forum/EditForumPost";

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
        <Route
          path="/create-forum-post"
          element={
            <PrivateRoute>
              <CreateForumPost />
            </PrivateRoute>
          }
        />
        <Route
          path="/edit-forum-post/:id"
          element={
            <PrivateRoute>
              <EditForumPost />
            </PrivateRoute>
          }
        />
        <Route path="/forum-post/:id" element={<ForumPost />} />
        <Route
          path="/collection"
          element={
            <PrivateRoute>
              <Collection />
            </PrivateRoute>
          }
        />
        <Route
          path="/edit-manga/:id"
          element={
            <AdminRoute>
              <EditManga />
            </AdminRoute>
          }
        />
        <Route
          path="/edit-volume/:id"
          element={
            <AdminRoute>
              <EditVolume />
            </AdminRoute>
          }
        />
        <Route path="/manga/:id" element={<Manga />} />
        <Route path="/manga/:id/volume/:id" element={<Volume />} />
        <Route
          path="/profile"
          element={
            <PrivateRoute>
              <Profile />
            </PrivateRoute>
          }
        />
        <Route
          path="/edit-featured-manga"
          element={
            <AdminRoute>
              <EditFeaturedManga />
            </AdminRoute>
          }
        />
        <Route
          path="/profile"
          element={
            <PrivateRoute>
              <Profile />
            </PrivateRoute>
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
