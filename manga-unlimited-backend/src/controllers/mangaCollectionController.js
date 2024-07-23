const Manga = require('../models/manga');
const User = require('../models/user');
const MangaCollection  = require('../models/mangaCollection');

const getCollectedMangaByUser = async (req, res) => {
    const { userId } = req.params;

    try {
        const collectedMangaIds = await MangaCollection.findAll({
            where: { user_id: userId },
            attributes: ['manga_id']
        });

        const mangaIds = collectedMangaIds.map(item => item.manga_id);

        const collectedManga = await Manga.findAll({
            where: { manga_id: mangaIds }
        });

        if (collectedManga.length > 0) {
            res.status(200).json(collectedManga);
        } else {
            res.status(404).json({ message: 'No manga collected by this user' });
        }
    } catch (error) {
        console.error('Error fetching collected manga:', error);
        res.status(500).json({ error: 'Internal Server Error' });
    }
};

const addMangaToCollection = async (req, res) => {
    const { userId, mangaId } = req.body;

    try {
        const user = await User.findByPk(userId);
        const manga = await Manga.findByPk(mangaId);

        if (!user || !manga) {
            return res.status(404).json({ error: 'User or Manga not found' });
        }

        await MangaCollection.create({ user_id: userId, manga_id: mangaId });

        res.status(201).json({ message: 'Manga added to collection' });
    } catch (error) {
        console.error('Error adding manga to collection:', error);
        res.status(500).json({ error: 'Failed to add manga to collection', details: error.message });
    }
};

const removeMangaFromCollection = async (req, res) => {
    const { userId, mangaId } = req.params;

    try {
        const result = await MangaCollection.destroy({
            where: { user_id: userId, manga_id: mangaId }
        });

        if (result > 0) {
            res.status(200).json({ message: 'Manga removed from collection' });
        } else {
            res.status(404).json({ message: 'Manga not found in collection' });
        }
    } catch (error) {
        console.error('Error removing manga from collection:', error);
        res.status(500).json({ error: 'Failed to remove manga from collection' });
    }
};

module.exports = {
    getCollectedMangaByUser,
    addMangaToCollection,
    removeMangaFromCollection
};