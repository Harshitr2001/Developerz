import multer from 'multer';

/** Reads an optional picture from a multipart form. JSON requests pass through untouched. */
export const readImage = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 5 * 1024 * 1024, files: 1, fields: 20, fieldSize: 20 * 1024 },
}).single('image');
