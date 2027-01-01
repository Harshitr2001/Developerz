import mongoose from 'mongoose';
import { HttpError } from './errors.js';

/** Checks one part of the request and keeps the cleaned values in req.valid. */
export const validate = (schema, source = 'body') => (req, res, next) => {
  const result = schema.safeParse(req[source] ?? {});
  if (!result.success) throw new HttpError(400, result.error.issues[0].message);
  req.valid = result.data;
  next();
};

export const checkId = (req, res, next, id) => {
  if (!mongoose.isObjectIdOrHexString(id)) throw new HttpError(404, 'Not found');
  next();
};
