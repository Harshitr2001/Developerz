import cors from 'cors';
import express from 'express';
import helmet from 'helmet';
import { config } from './config.js';
import { handleError, handleNotFound } from './middleware/errors.js';
import { apiRoutes } from './routes/index.js';

const localOrigin = /^http:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/;

const allowedOrigins = config.isProduction
  ? config.webOrigins
  : [localOrigin, ...config.webOrigins];

export const createApp = () => {
  const app = express();
  app.set('trust proxy', config.trustProxy);

  // Images are shown by the web build, which runs on another origin.
  app.use(helmet({ crossOriginResourcePolicy: { policy: 'cross-origin' } }));
  app.use(cors({ origin: allowedOrigins }));
  app.use(express.json({ limit: '100kb' }));

  if (!config.cloudinary) {
    app.use('/uploads', express.static(config.uploadsDir, { index: false, maxAge: '1d' }));
  }

  app.get('/health', (req, res) => res.json({ status: 'ok' }));
  app.use('/api', apiRoutes);

  app.use(handleNotFound);
  app.use(handleError);
  return app;
};
