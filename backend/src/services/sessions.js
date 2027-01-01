import jwt from 'jsonwebtoken';
import { config } from '../config.js';

const algorithm = 'HS256';

export const createSessionToken = (user) =>
  jwt.sign({ version: user.sessionVersion ?? 0 }, config.jwtSecret, {
    algorithm,
    subject: user.id,
    expiresIn: '7d',
  });

/** Returns null for a missing, expired or forged token. */
export const readSessionToken = (token) => {
  try {
    const { sub, version } = jwt.verify(token, config.jwtSecret, { algorithms: [algorithm] });
    return Number.isInteger(version) ? { userId: sub, version } : null;
  } catch {
    return null;
  }
};
