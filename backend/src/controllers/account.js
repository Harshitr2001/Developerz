import { deleteImage, saveImage } from '../services/images.js';
import { toAccount } from '../services/presenters.js';

export const getAccount = (req, res) => res.json(toAccount(req.user));

export const updateAccount = async (req, res) => {
  const { user } = req;
  const oldImageId = user.imageId;
  const picture = await saveImage(req.file);
  try {
    await user.set({ ...req.valid, ...picture }).save();
  } catch (error) {
    await deleteImage(picture.imageId);
    throw error;
  }
  if (picture.imageId) await deleteImage(oldImageId);
  res.json(toAccount(user));
};
