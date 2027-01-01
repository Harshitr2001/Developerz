import crypto from 'node:crypto';
import fs from 'node:fs/promises';
import path from 'node:path';
import { v2 as cloudinary } from 'cloudinary';
import { config } from '../config.js';
import { HttpError } from '../middleware/errors.js';

if (config.cloudinary) cloudinary.config(config.cloudinary);

/** Trusts the file's own first bytes, not the name or type the client sent. */
const detectType = (buffer) => {
  if (buffer.subarray(0, 3).equals(Buffer.from([0xff, 0xd8, 0xff]))) return 'jpg';
  if (buffer.subarray(0, 8).equals(Buffer.from('89504e470d0a1a0a', 'hex'))) return 'png';
  if (buffer.toString('latin1', 0, 4) === 'RIFF' && buffer.toString('latin1', 8, 12) === 'WEBP') {
    return 'webp';
  }
  throw new HttpError(400, 'The picture must be a JPEG, PNG or WebP file');
};

const saveToDisk = async (buffer, type) => {
  const imageId = `${crypto.randomUUID()}.${type}`;
  await fs.mkdir(config.uploadsDir, { recursive: true });
  await fs.writeFile(path.join(config.uploadsDir, imageId), buffer);
  return { image: `/uploads/${imageId}`, imageId };
};

const saveToCloudinary = (buffer) =>
  new Promise((resolve, reject) => {
    cloudinary.uploader
      .upload_stream({ folder: 'developerz', resource_type: 'image' }, (error, result) => {
        if (error) {
          console.error('Cloudinary upload failed:', error.message);
          reject(new HttpError(502, 'The picture could not be saved. Please try again later'));
        } else {
          resolve({ image: result.secure_url, imageId: result.public_id });
        }
      })
      .end(buffer);
  });

/** Stores an uploaded file and returns the fields to save on a user or project. */
export const saveImage = async (file) => {
  if (!file) return {};
  const type = detectType(file.buffer);
  return config.cloudinary ? saveToCloudinary(file.buffer) : saveToDisk(file.buffer, type);
};

/** A picture that cannot be deleted only wastes space, so this never fails the request. */
export const deleteImage = async (imageId) => {
  if (!imageId) return;
  try {
    if (config.cloudinary) await cloudinary.uploader.destroy(imageId);
    else await fs.rm(path.join(config.uploadsDir, path.basename(imageId)), { force: true });
  } catch (error) {
    console.error('Picture could not be deleted:', error.message);
  }
};
