import { z } from 'zod';
import { link, optionalText, tags, text } from './fields.js';

const email = z
  .string('Email is required')
  .trim()
  .toLowerCase()
  .max(254, 'Enter a valid email address')
  .pipe(z.email('Enter a valid email address'));

const newPassword = z
  .string('Password is required')
  .min(8, 'Password must be at least 8 characters')
  // bcrypt ignores everything after 72 bytes.
  .refine((value) => Buffer.byteLength(value) <= 72, 'Password is too long');

const code = z.string('Enter the 6-digit code').trim().regex(/^\d{6}$/, 'Enter the 6-digit code');

export const signUpSchema = z.object({ name: text('Name', 60), email, password: newPassword });
export const logInSchema = z.object({
  email,
  password: z.string('Password is required').min(1, 'Password is required'),
});
export const emailSchema = z.object({ email });
export const verifyEmailSchema = z.object({ email, code });
export const resetPasswordSchema = z.object({ email, code, password: newPassword });

export const profileSchema = z
  .object({
    name: text('Name', 60),
    bio: optionalText('Bio', 200),
    github: link('GitHub link'),
    linkedin: link('LinkedIn link'),
    twitter: link('Twitter link'),
    website: link('Website link'),
    skills: tags('Skills'),
  })
  .partial();

export const projectSchema = z.object({
  name: text('Project name', 80),
  about: text('Description', 1000),
  codeUrl: link('Code link').default(''),
  liveUrl: link('Live link').default(''),
  techStacksUsed: tags('Tech stack').default([]),
});
// A partial of projectSchema would fill in the defaults and wipe fields that were not sent.
export const projectUpdateSchema = z
  .object({
    name: text('Project name', 80),
    about: text('Description', 1000),
    codeUrl: link('Code link'),
    liveUrl: link('Live link'),
    techStacksUsed: tags('Tech stack'),
  })
  .partial();

export const voteSchema = z.object({
  vote: z.enum(['up', 'down'], 'Vote must be up or down'),
});
export const skillSchema = z.object({ name: text('Skill', 30) });
export const skillFilterSchema = z.object({ skill: text('Skill', 30).optional() });
export const searchSchema = z.object({ q: text('Search', 50) });
