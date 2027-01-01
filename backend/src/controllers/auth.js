import bcrypt from 'bcryptjs';
import { HttpError } from '../middleware/errors.js';
import { User } from '../models/user.js';
import { deleteImage, saveImage } from '../services/images.js';
import { sendCode, useCode } from '../services/oneTimeCodes.js';
import { toAccount } from '../services/presenters.js';
import { createSessionToken } from '../services/sessions.js';

const HASH_ROUNDS = 12;
const hashPassword = (password) => bcrypt.hash(password, HASH_ROUNDS);

// Compared when no account matches, so a wrong email takes as long as a wrong password.
const unusedHash = await hashPassword('no account has this password');

const session = (user) => ({ token: createSessionToken(user), user: toAccount(user) });

const emailTaken = () => new HttpError(409, 'An account with this email already exists');

export const signUp = async (req, res) => {
  const { name, email, password } = req.valid;
  if (await User.exists({ email })) throw emailTaken();

  const picture = await saveImage(req.file);
  let user;
  try {
    user = await User.create({
      name,
      email,
      password: await hashPassword(password),
      verified: false,
      ...picture,
    });
    await sendCode(user, 'verify-email');
  } catch (error) {
    // Undo everything, so the person can simply sign up again.
    if (user) await user.deleteOne();
    await deleteImage(picture.imageId);
    throw error.code === 11000 ? emailTaken() : error;
  }
  res.status(201).json({ message: `We sent a code to ${email}` });
};

export const logIn = async (req, res) => {
  const { email, password } = req.valid;
  const user = await User.findOne({ email }).select('+password');
  const matches = await bcrypt.compare(password, user?.password ?? unusedHash);
  if (!user || !matches) throw new HttpError(401, 'Wrong email or password');

  if (user.verified === false) {
    throw new HttpError(403, 'Verify your email to log in', 'EMAIL_NOT_VERIFIED');
  }
  res.json(session(user));
};

export const verifyEmail = async (req, res) => {
  const { email, code } = req.valid;
  const user = await User.findOne({ email });
  await useCode(user, 'verify-email', code);
  user.verified = true;
  await user.save();
  res.json(session(user));
};

// The next two give the same answer whether or not the account exists.

export const resendCode = async (req, res) => {
  const user = await User.findOne({ email: req.valid.email, verified: false });
  if (user) await sendCode(user, 'verify-email');
  res.json({ message: 'If this account needs verifying, a code is on its way' });
};

export const forgotPassword = async (req, res) => {
  const user = await User.findOne({ email: req.valid.email });
  if (user) await sendCode(user, 'reset-password');
  res.json({ message: 'If an account uses this email, a code is on its way' });
};

export const resetPassword = async (req, res) => {
  const { email, code, password } = req.valid;
  const user = await User.findOne({ email });
  await useCode(user, 'reset-password', code);

  user.password = await hashPassword(password);
  user.verified = true; // The code proved that the inbox is theirs.
  user.sessionVersion += 1;
  await user.save();
  res.json({ message: 'Password changed. You can log in now' });
};
