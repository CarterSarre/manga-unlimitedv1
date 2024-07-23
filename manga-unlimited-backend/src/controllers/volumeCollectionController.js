const VolumeCollection = require('../models/volumeCollection');

const addVolumeToCollection = async (req, res) => {
    const { userId, volumeId } = req.body;

    try {
        await VolumeCollection.create({ user_id: userId, volume_id: volumeId });
        res.status(201).json({ message: 'Volume added to collection' });
    } catch (error) {
        console.error('Error adding volume to collection:', error);
        res.status(500).json({ error: 'Failed to add volume to collection' });
    }
};

const removeVolumeFromCollection = async (req, res) => {
    const { userId, volumeId } = req.params;

    try {
        const result = await VolumeCollection.destroy({
            where: { user_id: userId, volume_id: volumeId }
        });

        if (result > 0) {
            res.status(200).json({ message: 'Volume removed from collection' });
        } else {
            res.status(404).json({ message: 'Volume not found in collection' });
        }
    } catch (error) {
        console.error('Error removing volume from collection:', error);
        res.status(500).json({ error: 'Failed to remove volume from collection' });
    }
};

module.exports = {
    addVolumeToCollection,
    removeVolumeFromCollection
};