import multer from 'multer';

/** An error whose message is safe to show to the user. */
export class HttpError extends Error {
  constructor(status, message, code) {
    super(message);
    this.status = status;
    this.code = code;
  }
}

const toHttpError = (error) => {
  if (error instanceof HttpError) return error;
  if (error instanceof multer.MulterError) {
    return error.code === 'LIMIT_FILE_SIZE'
      ? new HttpError(413, 'The picture must be 5 MB or smaller')
      : new HttpError(400, 'The uploaded file is not valid');
  }
  if (error.type === 'entity.parse.failed') return new HttpError(400, 'The request is not valid JSON');
  if (error.type === 'entity.too.large') return new HttpError(413, 'The request is too large');
  return null;
};

export const handleNotFound = (req, res, next) => next(new HttpError(404, 'Not found'));

// Express recognises error handlers by their four arguments.
// eslint-disable-next-line no-unused-vars
export const handleError = (error, req, res, next) => {
  const known = toHttpError(error);
  if (!known) console.error(error);
  const { status, message, code } = known ?? new HttpError(500, 'Something went wrong');
  res.status(status).json({ message, code });
};
