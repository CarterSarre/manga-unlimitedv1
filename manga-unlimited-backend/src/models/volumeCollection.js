// src/models/MangaCollection.js
const { Sequelize, DataTypes } = require('sequelize');
const db = require('../config/database');

const VolumeCollection = sequelize.define('VolumeCollection', {
    user_id: {
        type: DataTypes.INTEGER,
        references: {
            model: 'users',
            key: 'user_id'
        },
        allowNull: false
    },
    volume_id: {
        type: DataTypes.INTEGER,
        references: {
            model: 'volume',
            key: 'volume_id'
        },
        allowNull: false
    }
}, {
    tableName: 'volume_collection',
    timestamps: false,
    primaryKey: false
});

module.exports = VolumeCollection;
