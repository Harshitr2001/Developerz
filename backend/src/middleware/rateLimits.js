import { rateLimit } from 'express-rate-limit';
import { config } from '../config.js';
import { HttpError } from './errors.js';

const MINUTE = 60 * 1000;

const tooManyRequests = (req, res, next) =>
  next(new HttpError(429, 'Too many attempts. Please wait and try again'));

const limiter = (options) =>
  rateLimit({ standardHeaders: 'draft-8', legacyHeaders: false, handler: tooManyRequests, ...options });

/** Slows down password and code guessing from one address. */
export const authLimit = limiter({
  windowMs: 15 * MINUTE,
  limit: 50,
  skip: () => config.isTest,
});

/** Caps the codes sent to one inbox. Runs after validation, which cleans the email. */
export const codeEmailLimit = limiter({
  windowMs: 60 * MINUTE,
  limit: 5,
  keyGenerator: (req) => req.valid.email,
});
