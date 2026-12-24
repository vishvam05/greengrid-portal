const test = require('node:test');
const assert = require('node:assert');
const { createApp, summary, facilities } = require('../app');

async function call(options, url) {
  const server = createApp(options).listen(0);
  try {
    const res = await fetch(`http://127.0.0.1:${server.address().port}${url}`);
    return { status: res.status, body: await res.text() };
  } finally {
    server.close();
  }
}

test('health: healthy service returns 200 and version', async () => {
  const r = await call({ version: '1.2.3' }, '/health');
  assert.strictEqual(r.status, 200);
  assert.strictEqual(JSON.parse(r.body).version, '1.2.3');
});

test('data: correct facility information is returned', async () => {
  const r = await call({}, '/api/facilities');
  const names = JSON.parse(r.body).facilities.map(f => f.name);
  assert.deepStrictEqual(names, ['Coimbatore Solar Park', 'Madurai Solar Park', 'Tirunelveli Solar Park']);
});

test('business: totals are calculated correctly', () => {
  assert.deepStrictEqual(summary(facilities), { totalFacilities: 3, totalGeneration: 690, facilitiesOffline: 1 });
});

test('failure: an unhealthy release is identified', async () => {
  const r = await call({ broken: true }, '/health');
  assert.strictEqual(r.status, 503);
});
