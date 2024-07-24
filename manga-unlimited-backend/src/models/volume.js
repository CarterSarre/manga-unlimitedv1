const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');
const Manga = require('../models/manga'); // Adjust path if needed

const Volume = sequelize.define('Volume', {
    volume_id: {
        type: DataTypes.INTEGER,
        autoIncrement: true,
        primaryKey: true
    },
    manga_id: {
        type: DataTypes.INTEGER,
        references: {
            model: 'manga',
            key: 'manga_id'
        }
    },
    title: {
        type: DataTypes.STRING(255),
        allowNull: false
    },
    author: {
        type: DataTypes.STRING(255),
        allowNull: false
    },
    genre: {
        type: DataTypes.STRING(255),
        allowNull: false
    },
    synopsis: {
        type: DataTypes.TEXT
    },
    publish_Date: {
        type: DataTypes.DATE
    },
    status: {
        type: DataTypes.STRING(50),
        defaultValue: null
    },
    cover_image: {
        type: DataTypes.STRING(255),
        allowNull: false
    },
    rating: {
        type: DataTypes.DECIMAL(2, 1)
    }
}, {
    tableName: 'volume',
    timestamps: false
});

Volume.associate = (models) => {
    Volume.belongsTo(models.Manga, { foreignKey: 'manga_id' });
    Volume.hasMany(models.VolumeCollection, { foreignKey: 'volume_id' });
    Volume.hasMany(models.UserRatingsVolume, { foreignKey: 'volume_id' });
    Volume.hasMany(models.VolumeComments, { foreignKey: 'volume_id' });
};

module.exports = Volume;
