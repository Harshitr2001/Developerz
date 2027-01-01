import { User } from '../models/user.js';
import { readSessionToken } from '../services/sessions.js';
import { HttpError } from './errors.js';

const findSessionUser = async (req) => {
  const [scheme, token] = (req.get('authorization') ?? '').split(' ');
  const session = scheme === 'Bearer' ? readSessionToken(token) : null;
  if (!session) return null;
  const user = await User.findById(session.userId);
  return user?.sessionVersion === session.version ? user : null;
};

export const requireUser = async (req, res, next) => {
  req.user = await findSessionUser(req);
  if (!req.user) throw new HttpError(401, 'Please log in to continue', 'NOT_LOGGED_IN');
  next();
};

/** For public pages that show a little more to a logged-in developer. */
export const loadUser = async (req, res, next) => {
  req.user = await findSessionUser(req);
  next();
};
