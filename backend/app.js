// Express application setup: middleware, sessions, static files, routes.
const path = require('path');
const express = require('express');
const helmet = require('helmet');
const morgan = require('morgan');
const session = require('express-session');
const MySQLStore = require('express-mysql-session')(session);
const { pool } = require('./config/database');

const app = express();
const isProduction = process.env.NODE_ENV === 'production';

app.use(
  helmet({
    contentSecurityPolicy: {
      directives: {
        // Allow Bootstrap from the jsDelivr CDN.
        scriptSrc: ["'self'", 'https://cdn.jsdelivr.net'],
        styleSrc: ["'self'", 'https://cdn.jsdelivr.net'],
        fontSrc: ["'self'", 'https://cdn.jsdelivr.net'],
      },
    },
  })
);
app.use(morgan(isProduction ? 'combined' : 'dev'));
app.use(express.json());
app.use(express.urlencoded({ extended: false }));

// Sessions are stored in MySQL (table created automatically).
app.use(
  session({
    name: 'dams.sid',
    secret: process.env.SESSION_SECRET,
    store: new MySQLStore({ createDatabaseTable: true }, pool),
    resave: false,
    saveUninitialized: false,
    cookie: {
      httpOnly: true,
      sameSite: 'lax',
      secure: isProduction,
      maxAge: 1000 * 60 * 60 * 8, // 8 hours
    },
  })
);

// Frontend pages (HTML/CSS/JS + Bootstrap).
app.use(express.static(path.join(__dirname, '..', 'frontend', 'public')));

// API routes
app.get('/api/health', (req, res) => {
  res.json({ status: 'ok' });
});

// Unknown API route
app.use('/api', (req, res) => {
  res.status(404).json({ error: 'Not found' });
});

// Central error handler
// eslint-disable-next-line no-unused-vars
app.use((err, req, res, next) => {
  console.error(err);
  res.status(err.status || 500).json({
    error: isProduction ? 'Something went wrong' : err.message,
  });
});

module.exports = app;
