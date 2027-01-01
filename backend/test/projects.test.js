import assert from 'node:assert/strict';
import fs from 'node:fs/promises';
import path from 'node:path';
import { after, describe, it } from 'node:test';
import { api, createDeveloper, createProject, png, useTestDatabase } from './helpers.js';
import { config } from '../src/config.js';

const savedImages = [];
const exists = (image) =>
  fs.access(path.join(config.uploadsDir, path.basename(image))).then(
    () => true,
    () => false,
  );

describe('Projects', () => {
  useTestDatabase();
  after(() =>
    Promise.all(
      savedImages.map((image) => fs.rm(path.join(config.uploadsDir, path.basename(image)), { force: true })),
    ),
  );

  it('takes the developer from the session, not from the request', async () => {
    const asha = await createDeveloper('asha');
    const rohan = await createDeveloper('rohan');
    const project = await createProject(asha, { developer: rohan.id, upvotes: [rohan.id] });
    assert.equal(project.developer.id, asha.id);
    assert.equal(project.upvotes, 0);
  });

  it('only lets the owner change or delete a project', async () => {
    const asha = await createDeveloper('asha');
    const rohan = await createDeveloper('rohan');
    const { id } = await createProject(asha);

    await api.patch(`/api/projects/${id}`).send({ name: 'Mine' }).expect(401);
    await api.patch(`/api/projects/${id}`).set(rohan.auth).send({ name: 'Mine' }).expect(403);
    await api.delete(`/api/projects/${id}`).set(rohan.auth).expect(403);

    const { body } = await api.patch(`/api/projects/${id}`).set(asha.auth).send({ name: 'New' }).expect(200);
    assert.equal(body.name, 'New');
    assert.deepEqual(body.techStacksUsed, ['Flutter']);

    await api.delete(`/api/projects/${id}`).set(asha.auth).expect(204);
    await api.get(`/api/projects/${id}`).expect(404);
  });

  it('keeps one vote per developer', async () => {
    const asha = await createDeveloper('asha');
    const rohan = await createDeveloper('rohan');
    const { id } = await createProject(asha);
    const vote = (developer, value) =>
      api.put(`/api/projects/${id}/vote`).set(developer.auth).send({ vote: value });

    await Promise.all(Array.from({ length: 6 }, () => vote(rohan, 'up').expect(200)));
    await vote(asha, 'up');
    const { body } = await vote(rohan, 'down').expect(200);
    assert.deepEqual([body.upvotes, body.downvotes, body.myVote], [1, 1, 'down']);

    await vote(rohan, 'sideways').expect(400);
    await api.put(`/api/projects/${id}/vote`).send({ vote: 'up' }).expect(401);
    const asGuest = await api.get(`/api/projects/${id}`);
    assert.equal(asGuest.body.myVote, null);
  });

  it('refuses links that are not web addresses', async () => {
    const asha = await createDeveloper('asha');
    await api
      .post('/api/projects')
      .set(asha.auth)
      .send({ name: 'Trailmix', about: 'A log', liveUrl: 'javascript:alert(1)' })
      .expect(400);
  });

  it('stores a picture, and removes it when replaced or deleted', async () => {
    const asha = await createDeveloper('asha');
    const created = await api
      .post('/api/projects')
      .set(asha.auth)
      .field('name', 'Trailmix')
      .field('about', 'A log')
      .field('techStacksUsed', '["Flutter","flutter","Dart"]')
      .attach('image', png, 'cover.png')
      .expect(201);
    savedImages.push(created.body.image);
    assert.deepEqual(created.body.techStacksUsed, ['flutter', 'Dart']);
    await api.get(created.body.image).expect(200).expect('Content-Type', 'image/png');

    const url = `/api/projects/${created.body.id}`;
    const replaced = await api.patch(url).set(asha.auth).attach('image', png, 'new.png').expect(200);
    savedImages.push(replaced.body.image);
    assert.equal(await exists(created.body.image), false);

    await api.delete(url).set(asha.auth).expect(204);
    assert.equal(await exists(replaced.body.image), false);
  });

  it('refuses a file that only claims to be a picture', async () => {
    const asha = await createDeveloper('asha');
    await api
      .post('/api/projects')
      .set(asha.auth)
      .field('name', 'Trailmix')
      .field('about', 'A log')
      .attach('image', Buffer.from('<script>alert(1)</script>'), {
        filename: 'cover.png',
        contentType: 'image/png',
      })
      .expect(400);
  });

  it('answers 404 for an id that is not an id', async () => {
    await api.get('/api/projects/nonsense').expect(404);
  });
});
