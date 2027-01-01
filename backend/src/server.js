import { createApp } from './app.js';
import { config } from './config.js';
import { connectDatabase, disconnectDatabase } from './database.js';

await connectDatabase();

const server = createApp().listen(config.port, (error) => {
  if (error) throw error;
  console.log(`Developerz API is running on http://localhost:${config.port}`);
  if (!config.smtp) console.log('Email is not set up: codes are printed here.');
});

const shutDown = () => {
  server.close(() => disconnectDatabase());
};
process.on('SIGINT', shutDown);
process.on('SIGTERM', shutDown);
