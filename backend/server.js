// Entry point: loads environment variables, checks the database, starts the server.
require('dotenv').config();

if (!process.env.SESSION_SECRET) {
  console.error('SESSION_SECRET is missing. Copy .env.example to .env and fill it in.');
  process.exit(1);
}

const app = require('./app');
const { testConnection } = require('./config/database');

const PORT = Number(process.env.PORT) || 3000;

testConnection()
  .then(() => console.log('Connected to MySQL'))
  .catch((err) => console.warn(`MySQL not reachable yet: ${err.message}`));

app.listen(PORT, () => {
  console.log(`DAMS running at http://localhost:${PORT}`);
});
