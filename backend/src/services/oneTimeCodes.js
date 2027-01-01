import crypto from 'node:crypto';
import { config } from '../config.js';
import { HttpError } from '../middleware/errors.js';
import { OneTimeCode } from '../models/oneTimeCode.js';
import { sendMail } from './mailer.js';

const LIFETIME_MINUTES = 10;
const MAX_ATTEMPTS = 5;
const RESEND_AFTER_MS = 60 * 1000;

const emails = {
  'verify-email': {
    subject: 'Verify your Developerz account',
    intro: 'Your verification code is',
  },
  'reset-password': {
    subject: 'Reset your Developerz password',
    intro: 'Your password reset code is',
  },
};

const hashCode = (userId, purpose, code) =>
  crypto.createHmac('sha256', config.jwtSecret).update(`${userId}:${purpose}:${code}`).digest('hex');

/** Emails a new code, which replaces any older one. Does nothing within a minute of the last. */
export const sendCode = async (user, purpose) => {
  const now = Date.now();
  const previous = await OneTimeCode.findOne({ user: user._id, purpose });
  if (previous && now - previous.sentAt.getTime() < RESEND_AFTER_MS) return;

  const code = crypto.randomInt(1_000_000).toString().padStart(6, '0');
  await OneTimeCode.updateOne(
    { user: user._id, purpose },
    {
      codeHash: hashCode(user.id, purpose, code),
      attempts: 0,
      sentAt: new Date(now),
      expiresAt: new Date(now + LIFETIME_MINUTES * 60 * 1000),
    },
    { upsert: true },
  );

  const { subject, intro } = emails[purpose];
  try {
    await sendMail({
      to: user.email,
      subject,
      text: `${intro} ${code}. It works once and expires in ${LIFETIME_MINUTES} minutes.\nIf you did not ask for it, ignore this email.`,
    });
  } catch (error) {
    await OneTimeCode.deleteOne({ user: user._id, purpose });
    throw error;
  }
};

/** Uses up a code. Every try is counted before comparing, so parallel guesses gain nothing. */
export const useCode = async (user, purpose, code) => {
  const invalid = new HttpError(400, 'That code is wrong or has expired', 'INVALID_CODE');
  if (!user) throw invalid;

  const stored = await OneTimeCode.findOneAndUpdate(
    { user: user._id, purpose, expiresAt: { $gt: new Date() }, attempts: { $lt: MAX_ATTEMPTS } },
    { $inc: { attempts: 1 } },
  );
  if (!stored) throw invalid;

  const expected = Buffer.from(stored.codeHash);
  const received = Buffer.from(hashCode(user.id, purpose, code));
  if (!crypto.timingSafeEqual(expected, received)) throw invalid;

  const { deletedCount } = await OneTimeCode.deleteOne({
    _id: stored._id,
    codeHash: stored.codeHash,
  });
  if (deletedCount === 0) throw invalid;
};
