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
        <Route path="/login" element={<Login />} />
        <Route path="/register" element={<Register />} />
        <Route path="/forgot-password" element={<ForgotPassword />} />
        <Route path="/reset-password/:token" element={<ResetPassword />} />
        <Route path="/manga/browse" element={<Browse />} />
        <Route path="/forumS" element={<Forum />} />
        <Route
          path="/forums/new-post"
          element={
            <PrivateRoute>
              <CreateForumPost />
            </PrivateRoute>
          }
        />
        <Route
          path="/forums/edit/:id"
          element={
            <PrivateRoute>
              <EditForumPost />
            </PrivateRoute>
          }
        />
        <Route path="/forums/:id" element={<ForumPost />} />
        <Route
          path="/user/collection"
          element={
            <PrivateRoute>
              <Collection />
            </PrivateRoute>
          }
        />
        <Route
          path="/admin/manga/edit/:id"
          element={
            <AdminRoute>
              <EditManga />
            </AdminRoute>
          }
        />
        <Route
          path="/admin/volume/edit/:id"
          element={
            <AdminRoute>
              <EditVolume />
            </AdminRoute>
          }
        />
        <Route path="/manga/:mangaId" element={<Manga />} />
        <Route path="/manga/:mangaId/volume/:volumeId" element={<Volume />} />
        <Route
          path="/user/profile"
          element={
            <PrivateRoute>
              <Profile />
            </PrivateRoute>
          }
        />
        <Route
          path="/admin/manga/featured/edit"
          element={
            <AdminRoute>
              <EditFeaturedManga />
            </AdminRoute>
          }
        />
        <Route
          path="/admin/manga/new"
          element={
            <AdminRoute>
              <AddNewManga />
            </AdminRoute>
          }
        />
        <Route
          path="/admin/volume/new"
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
