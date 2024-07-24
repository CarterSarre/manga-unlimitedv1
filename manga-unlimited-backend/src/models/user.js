const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');
const Roles = require('../models/roles');

const Users = sequelize.define('Users', {
    user_id: {
        type: DataTypes.INTEGER,
        autoIncrement: true,
        primaryKey: true
    },
    username: {
        type: DataTypes.STRING(255),
        allowNull: false
    },
    email: {
        type: DataTypes.STRING(255),
        allowNull: false
    },
    password: {
        type: DataTypes.STRING(255),
        allowNull: false
    },
    role_id: {
        type: DataTypes.INTEGER,
        references: {
            model: 'roles',
            key: 'role_id'
        }
    }
}, {
    tableName: 'users',
    timestamps: false
});

Users.associate = (models) => {
    Users.belongsTo(models.Roles, { foreignKey: 'role_id' });
    Users.hasMany(models.MangaCollection, { foreignKey: 'user_id' });
    Users.hasMany(models.VolumeCollection, { foreignKey: 'user_id' });
    Users.hasMany(models.UserRatingsManga, { foreignKey: 'user_id' });
    Users.hasMany(models.UserRatingsVolume, { foreignKey: 'user_id' });
    Users.hasMany(models.VolumeComments, { foreignKey: 'user_id' });
    Users.hasMany(models.ForumPost, { foreignKey: 'user_id' });
    Users.hasMany(models.ForumComment, { foreignKey: 'user_id' });
};

module.exports = Users;
