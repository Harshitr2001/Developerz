import mongoose from 'mongoose';
import { after, before, beforeEach, mock } from 'node:test';
import request from 'supertest';

// Set before the app is loaded, because config.js reads the environment once.
process.env.NODE_ENV = 'test';
process.env.DB_URL = 'mongodb://127.0.0.1:27017/developerz_test';
process.env.JWT_SECRET = 'only-used-by-the-automated-tests-0123456789';

const { createApp } = await import('../src/app.js');
const { connectDatabase, disconnectDatabase } = await import('../src/database.js');

export const api = request(createApp());
export const password = 'correct-horse-9';

// A valid 1x1 PNG.
export const png = Buffer.from(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
  'base64',
);

let printed;

/** Connects to the test database, empties it before each test and captures printed emails. */
export const useTestDatabase = () => {
  before(async () => {
    printed = mock.method(console, 'log', () => {});
    await connectDatabase();
  });
  beforeEach(async () => {
    printed.mock.resetCalls();
    for (const collection of await mongoose.connection.db.collections()) {
      await collection.deleteMany({});
    }
  });
  after(async () => {
    await mongoose.connection.dropDatabase();
    await disconnectDatabase();
    printed.mock.restore();
  });
};

export const sentEmails = () => printed.mock.calls.map((call) => String(call.arguments[0]));

export const lastCode = () => sentEmails().at(-1).match(/\b\d{6}\b/)[0];

export const signUp = (email, name = 'Test Developer') =>
  api.post('/api/auth/signup').send({ name, email, password });

/** Signs up, verifies the email and returns the token and user. */
export const createDeveloper = async (key) => {
  const email = `${key}@example.com`;
  await signUp(email, key).expect(201);
  const { body } = await api
    .post('/api/auth/verify-email')
    .send({ email, code: lastCode() })
    .expect(200);
  return { ...body.user, token: body.token, auth: { Authorization: `Bearer ${body.token}` } };
};

export const createProject = async (developer, fields = {}) => {
  const { body } = await api
    .post('/api/projects')
    .set(developer.auth)
    .send({ name: 'Trailmix', about: 'A hiking log', techStacksUsed: ['Flutter'], ...fields })
    .expect(201);
  return body;
};
