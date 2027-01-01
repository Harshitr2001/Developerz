import { Router } from 'express';
import * as auth from '../controllers/auth.js';
import { authLimit, codeEmailLimit } from '../middleware/rateLimits.js';
import { readImage } from '../middleware/upload.js';
import { validate } from '../middleware/validate.js';
import * as schemas from '../validation/schemas.js';

export const authRoutes = Router();

authRoutes.use(authLimit);
authRoutes.post('/signup', readImage, validate(schemas.signUpSchema), auth.signUp);
authRoutes.post('/login', validate(schemas.logInSchema), auth.logIn);
authRoutes.post('/verify-email', validate(schemas.verifyEmailSchema), auth.verifyEmail);
authRoutes.post('/resend-code', validate(schemas.emailSchema), codeEmailLimit, auth.resendCode);
authRoutes.post(
  '/forgot-password',
  validate(schemas.emailSchema),
  codeEmailLimit,
  auth.forgotPassword,
);
authRoutes.post('/reset-password', validate(schemas.resetPasswordSchema), auth.resetPassword);
