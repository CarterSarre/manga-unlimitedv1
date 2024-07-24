// server.js

const express = require('express');
const bodyParser = require('body-parser');
const mangaRoutes = require('./routes/mangaRoutes');
const volumeCollectionRoutes = require('./routes/volumeCollectionRoutes');
const mangaCollectionRoutes = require('./routes/mangaCollectionRoutes');
const userRoutes = require('./routes/userRoutes')
const sequelize = require('./config/database');

const app = express();

app.use(bodyParser.json());
app.use('/api', mangaRoutes);
app.use('/api', mangaCollectionRoutes);
app.use('/api', volumeCollectionRoutes);
app.use('/api', userRoutes);

const PORT = process.env.PORT || 3000;

// Sync database
sequelize.sync()
  .then(() => {
    console.log('Database synchronized');
    app.listen(PORT, () => {
      console.log(`Server is running on port ${PORT}`);
    });
  })
  .catch(err => {
    console.error('Unable to connect to the database:', err);
  });
