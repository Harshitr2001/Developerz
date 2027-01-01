import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import './helpers.js';

const { loadConfig } = await import('../src/config.js');

const base = { DB_URL: 'mongodb://127.0.0.1:27017/x', JWT_SECRET: 'x'.repeat(32) };
const email = { SMTP_USER: 'a@example.com', SMTP_PASSWORD: 'secret' };
const cloudinary = {
  CLOUDINARY_CLOUD_NAME: 'name',
  CLOUDINARY_API_KEY: 'key',
  CLOUDINARY_API_SECRET: 'secret',
};

describe('Settings', () => {
  it('allows the local fallbacks in development only', () => {
    const local = loadConfig({ ...base, NODE_ENV: 'development' });
    assert.equal(local.smtp, null);
    assert.equal(local.cloudinary, null);

    assert.throws(() => loadConfig(base), /Email settings are incomplete/);
    assert.throws(() => loadConfig({ ...base, ...email }), /Cloudinary settings are incomplete/);
    assert.equal(loadConfig({ ...base, ...email, ...cloudinary }).isProduction, true);
  });

  it('stops on a missing or weak secret and on half-filled keys', () => {
    assert.throws(() => loadConfig({ ...base, JWT_SECRET: 'short' }), /JWT_SECRET/);
    assert.throws(
      () => loadConfig({ ...base, NODE_ENV: 'development', SMTP_USER: 'a@example.com' }),
      /SMTP_PASSWORD/,
    );
  });
});
