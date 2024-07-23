const express = require('express');
const router = express.Router();
const mangaCollectionController = require('../controllers/mangaCollectionController');

router.post('/collection', mangaCollectionController.addMangaToCollection);
router.get('/collection/:userId', mangaCollectionController.getCollectedMangaByUser);
router.delete('/collection/:userId/:mangaId', mangaCollectionController.removeMangaFromCollection);

module.exports = router;