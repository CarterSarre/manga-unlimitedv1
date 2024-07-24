const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');
const Users = require('../models/user'); // Adjust path if needed
const Volume = require('../models/volume'); // Adjust path if needed
const Manga = require('../models/manga'); // Adjust path if needed

const VolumeCollection = sequelize.define('VolumeCollection', {
    user_id: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        references: {
            model: 'users',
            key: 'user_id'
        }
    },
    volume_id: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        references: {
            model: 'volume',
            key: 'volume_id'
        }
    },
    manga_id: {
        type: DataTypes.INTEGER,
        references: {
            model: 'manga',
            key: 'manga_id'
        }
    }
}, {
    tableName: 'volume_collection',
    timestamps: false
});

VolumeCollection.associate = (models) => {
    VolumeCollection.belongsTo(models.Users, { foreignKey: 'user_id' });
    VolumeCollection.belongsTo(models.Volume, { foreignKey: 'volume_id' });
    VolumeCollection.belongsTo(models.Manga, { foreignKey: 'manga_id' });
};

module.exports = VolumeCollection;
