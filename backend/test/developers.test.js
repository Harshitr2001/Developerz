import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import { api, createDeveloper, createProject, lastCode, password, signUp, useTestDatabase } from './helpers.js';

describe('Developers', () => {
  useTestDatabase();

  it('never shows an email or password in public', async () => {
    const asha = await createDeveloper('asha');
    const pages = ['/api/developers', `/api/developers/${asha.id}`, '/api/search?q=asha'];
    for (const page of pages) {
      const { text } = await api.get(page).expect(200);
      assert.ok(text.includes(asha.id));
      assert.ok(!text.includes('asha@example.com') && !text.includes('password'), page);
    }
  });

  it('hides accounts that have not verified their email', async () => {
    await signUp('ghost@example.com', 'Ghost');
    const { body } = await api.get('/api/developers');
    assert.deepEqual(body, []);
  });

  it('updates only the profile fields', async () => {
    const asha = await createDeveloper('asha');
    const { body } = await api
      .patch('/api/me')
      .set(asha.auth)
      .send({ bio: 'Hello', skills: ['Go'], email: 'other@example.com', password: 'hacked-hash' })
      .expect(200);
    assert.deepEqual([body.bio, body.skills, body.email], ['Hello', ['Go'], 'asha@example.com']);
    await api.post('/api/auth/login').send({ email: 'asha@example.com', password }).expect(200);
  });

  it('follows and unfollows, once per pair', async () => {
    const asha = await createDeveloper('asha');
    const rohan = await createDeveloper('rohan');
    const url = `/api/developers/${rohan.id}`;

    await api.put(`${url}/follow`).expect(401);
    await api.put(`/api/developers/${asha.id}/follow`).set(asha.auth).expect(400);
    await api.put(`${url}/follow`).set(asha.auth).expect(200);
    await api.put(`${url}/follow`).set(asha.auth).expect(200);

    const followed = await api.get(url).set(asha.auth);
    assert.deepEqual([followed.body.followers, followed.body.isFollowing], [1, true]);
    const followers = await api.get(`${url}/followers`);
    assert.deepEqual(followers.body.map((item) => item.name), ['asha']);
    const following = await api.get(`/api/developers/${asha.id}/following`);
    assert.deepEqual(following.body.map((item) => item.name), ['rohan']);

    await api.delete(`${url}/follow`).set(asha.auth).expect(200);
    const unfollowed = await api.get(url).set(asha.auth);
    assert.deepEqual([unfollowed.body.followers, unfollowed.body.isFollowing], [0, false]);
  });

  it('searches names and skills, and treats symbols as plain text', async () => {
    const asha = await createDeveloper('asha');
    await api.patch('/api/me').set(asha.auth).send({ skills: ['C++'] });
    await createProject(asha, { name: 'Trailmix' });

    const bySkill = await api.get('/api/search').query({ q: 'c++' }).expect(200);
    assert.equal(bySkill.body.developers.length, 1);
    const byPart = await api.get('/api/search').query({ q: 'MIX' });
    assert.equal(byPart.body.projects.length, 1);
    const symbols = await api.get('/api/search').query({ q: '.*' });
    assert.deepEqual(symbols.body, { developers: [], projects: [] });
    const filtered = await api.get('/api/developers').query({ skill: 'c++' });
    assert.equal(filtered.body.length, 1);
  });

  it('lists each skill once', async () => {
    const asha = await createDeveloper('asha');
    await api.post('/api/skills').send({ name: 'Go' }).expect(401);
    await api.post('/api/skills').set(asha.auth).send({ name: 'Go' }).expect(201);
    await api.post('/api/skills').set(asha.auth).send({ name: 'go' }).expect(409);
    const { body } = await api.get('/api/skills');
    assert.deepEqual(body, ['Go']);
  });

  it('removes the account again when its picture is not valid', async () => {
    const send = (file) =>
      api
        .post('/api/auth/signup')
        .field({ name: 'Asha', email: 'asha@example.com', password })
        .attach('image', file, 'me.png');
    await send(Buffer.from('not a picture')).expect(400);
    await signUp('asha@example.com').expect(201);
    assert.match(lastCode(), /^\d{6}$/);
  });
});
