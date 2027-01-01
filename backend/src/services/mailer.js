import nodemailer from 'nodemailer';
import { config } from '../config.js';
import { HttpError } from '../middleware/errors.js';

const transport = config.smtp
  ? nodemailer.createTransport({
      host: config.smtp.host,
      port: config.smtp.port,
      secure: config.smtp.port === 465,
      requireTLS: config.smtp.port !== 465,
      auth: { user: config.smtp.user, pass: config.smtp.password },
    })
  : null;

/** Sends an email, or prints it when email is not set up. config.js forbids that in production. */
export const sendMail = async ({ to, subject, text }) => {
  if (!transport) {
    console.log(`\n--- Email to ${to}: ${subject}\n${text}\n---`);
    return;
  }
  try {
    await transport.sendMail({ from: config.smtp.from, to, subject, text });
  } catch (error) {
    console.error('Email could not be sent:', error.message);
    throw new HttpError(502, 'The email could not be sent. Please try again later');
  }
};
