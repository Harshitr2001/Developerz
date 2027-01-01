import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import { api, createDeveloper, lastCode, password, sentEmails, signUp, useTestDatabase } from './helpers.js';
import { OneTimeCode } from '../src/models/oneTimeCode.js';
import { User } from '../src/models/user.js';

const email = 'asha@example.com';
const logIn = (secret = password) => api.post('/api/auth/login').send({ email, password: secret });
const verify = (code) => api.post('/api/auth/verify-email').send({ email, code });
const wrongCode = () => (lastCode() === '000000' ? '000001' : '000000');
const allowNewCode = () => OneTimeCode.updateMany({}, { sentAt: new Date(0) });

describe('Accounts', () => {
  useTestDatabase();

  it('never returns the code or password, and stores both hashed', async () => {
    const response = await signUp(email).expect(201);
    assert.ok(!response.text.includes(lastCode()));

    const stored = await OneTimeCode.findOne();
    assert.ok(!JSON.stringify(stored).includes(lastCode()));
    const user = await User.findOne({ email }).select('+password');
    assert.notEqual(user.password, password);
  });

  it('blocks login until the email is verified', async () => {
    await signUp(email);
    const blocked = await logIn().expect(403);
    assert.equal(blocked.body.code, 'EMAIL_NOT_VERIFIED');

    await verify(lastCode()).expect(200);
    const { body } = await logIn().expect(200);
    assert.equal(body.user.email, email);
    assert.equal(body.user.password, undefined);
  });

  it('lets accounts from before email checks log in', async () => {
    await signUp(email);
    await User.updateOne({ email }, { $unset: { verified: 1, sessionVersion: 1 } });
    const { body } = await logIn().expect(200);
    await api.get('/api/me').set('Authorization', `Bearer ${body.token}`).expect(200);
  });

  it('accepts a code once', async () => {
    await signUp(email);
    await verify(lastCode()).expect(200);
    await verify(lastCode()).expect(400);
  });

  it('refuses the right code after five wrong ones', async () => {
    await signUp(email);
    await Promise.all(Array.from({ length: 5 }, () => verify(wrongCode()).expect(400)));
    await verify(lastCode()).expect(400);
  });

  it('refuses an expired code', async () => {
    await signUp(email);
    await OneTimeCode.updateMany({}, { expiresAt: new Date(Date.now() - 1000) });
    await verify(lastCode()).expect(400);
  });

  it('does not accept a verification code for a password reset', async () => {
    await signUp(email);
    await api
      .post('/api/auth/reset-password')
      .send({ email, code: lastCode(), password: 'another-pass-1' })
      .expect(400);
  });

  it('resets the password and ends older sessions', async () => {
    const developer = await createDeveloper('asha');
    await api.post('/api/auth/forgot-password').send({ email }).expect(200);
    await api
      .post('/api/auth/reset-password')
      .send({ email, code: lastCode(), password: 'another-pass-1' })
      .expect(200);

    await api.get('/api/me').set(developer.auth).expect(401);
    await logIn().expect(401);
    await logIn('another-pass-1').expect(200);
  });

  it('answers the same for unknown emails and sends nothing', async () => {
    await createDeveloper('asha');
    const known = await api.post('/api/auth/forgot-password').send({ email });
    const count = sentEmails().length;
    const unknown = await api.post('/api/auth/forgot-password').send({ email: 'nobody@example.com' });
    assert.deepEqual(unknown.body, known.body);
    assert.equal(unknown.status, known.status);
    assert.equal(sentEmails().length, count);
  });

  it('waits a minute between codes and caps them per inbox', async () => {
    const inbox = 'busy@example.com';
    await signUp(inbox);
    const resend = () => api.post('/api/auth/resend-code').send({ email: inbox });

    await resend().expect(200);
    assert.equal(sentEmails().length, 1);

    await allowNewCode();
    for (let i = 0; i < 4; i += 1) await resend().expect(200);
    await resend().expect(429);
  });

  it('refuses a second account with the same email', async () => {
    await signUp(email).expect(201);
    await signUp('ASHA@example.com').expect(409);
  });

  it('rejects missing, forged and non-text credentials', async () => {
    await api.get('/api/me').expect(401);
    await api.get('/api/me').set('Authorization', 'Bearer not-a-token').expect(401);
    await api.post('/api/auth/login').send({ email: { $ne: '' }, password: { $ne: '' } }).expect(400);
  });
});
