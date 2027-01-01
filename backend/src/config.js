import path from 'node:path';
import { z } from 'zod';

const backendDir = path.resolve(import.meta.dirname, '..');

// Tests set their own values, so a developer's real keys can never be picked up by a test run.
if (process.env.NODE_ENV !== 'test') {
  try {
    process.loadEnvFile(path.join(backendDir, '.env'));
  } catch (error) {
    if (error.code !== 'ENOENT') throw error;
  }
}

const optionalText = z
  .string()
  .trim()
  .optional()
  .transform((value) => value || undefined);

const envSchema = z.object({
  // Missing means production, so the local-only fallbacks are off unless asked for.
  NODE_ENV: z.enum(['development', 'test', 'production']).default('production'),
  PORT: z.coerce.number().int().positive().default(4211),
  DB_URL: z.string().regex(/^mongodb(\+srv)?:\/\//, 'must be a MongoDB URL'),
  JWT_SECRET: z.string().min(32, 'must be at least 32 characters'),
  SMTP_HOST: z.string().default('smtp.gmail.com'),
  SMTP_PORT: z.coerce.number().int().positive().default(465),
  SMTP_USER: optionalText,
  SMTP_PASSWORD: optionalText,
  MAIL_FROM: optionalText,
  CLOUDINARY_CLOUD_NAME: optionalText,
  CLOUDINARY_API_KEY: optionalText,
  CLOUDINARY_API_SECRET: optionalText,
  WEB_ORIGINS: z
    .string()
    .default('')
    .transform((value) =>
      value
        .split(',')
        .map((origin) => origin.trim().replace(/\/+$/, ''))
        .filter(Boolean),
    ),
  TRUST_PROXY: z.coerce.number().int().nonnegative().default(0),
});

const serviceKeys = {
  Email: ['SMTP_USER', 'SMTP_PASSWORD'],
  Cloudinary: ['CLOUDINARY_CLOUD_NAME', 'CLOUDINARY_API_KEY', 'CLOUDINARY_API_SECRET'],
};

/** Validates the environment and turns it into the settings used by the rest of the server. */
export const loadConfig = (source) => {
  const parsed = envSchema.safeParse(source);
  if (!parsed.success) {
    throw new Error(`Invalid environment settings:\n${z.prettifyError(parsed.error)}`);
  }

  const env = parsed.data;
  const isProduction = env.NODE_ENV === 'production';

  const isConfigured = (service) => {
    const keys = serviceKeys[service];
    const missing = keys.filter((key) => !env[key]);
    if (missing.length === 0) return true;
    if (isProduction || missing.length < keys.length) {
      throw new Error(`${service} settings are incomplete. Missing: ${missing.join(', ')}`);
    }
    return false;
  };

  return {
    isProduction,
    isTest: env.NODE_ENV === 'test',
    port: env.PORT,
    dbUrl: env.DB_URL,
    jwtSecret: env.JWT_SECRET,
    webOrigins: env.WEB_ORIGINS,
    trustProxy: env.TRUST_PROXY,
    uploadsDir: path.join(backendDir, 'uploads'),
    // null means: print emails in the terminal and keep images on disk.
    smtp: isConfigured('Email')
      ? {
          host: env.SMTP_HOST,
          port: env.SMTP_PORT,
          user: env.SMTP_USER,
          password: env.SMTP_PASSWORD,
          from: env.MAIL_FROM ?? env.SMTP_USER,
        }
      : null,
    cloudinary: isConfigured('Cloudinary')
      ? {
          cloud_name: env.CLOUDINARY_CLOUD_NAME,
          api_key: env.CLOUDINARY_API_KEY,
          api_secret: env.CLOUDINARY_API_SECRET,
          secure: true,
        }
      : null,
  };
};

export const config = loadConfig(process.env);
