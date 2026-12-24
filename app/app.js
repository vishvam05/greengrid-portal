const express = require('express');
const path = require('path');
const crypto = require('crypto');
const facilities = require('./facilities.json');

function summary(list) {
  return {
    totalFacilities: list.length,
    totalGeneration: list.reduce((sum, f) => sum + f.generation, 0),
    facilitiesOffline: list.filter(f => f.status === 'Offline').length
  };
}

const log = (level, data) => console.log(JSON.stringify({ time: new Date().toISOString(), level, ...data }));

function createApp({ version = 'dev', broken = false } = {}) {
  const app = express();

  // request id + one log line per request
  app.use((req, res, next) => {
    const start = Date.now();
    const requestId = req.get('x-request-id') || crypto.randomUUID();
    res.set('x-request-id', requestId);
    res.on('finish', () => log(res.statusCode >= 500 ? 'error' : 'info', {
      event: 'request', requestId, method: req.method, path: req.path,
      status: res.statusCode, durationMs: Date.now() - start
    }));
    next();
  });

  app.get('/health', (req, res) => broken
    ? res.status(503).json({ status: 'unhealthy', version })
    : res.json({ status: 'ok', version }));

  // controlled failure: the whole portal stops serving data
  app.use((req, res, next) => {
    if (!broken) return next();
    log('error', { event: 'app_error', message: 'Simulated release failure (BREAK_APP=true)' });
    res.status(503).send('Solar Operations Portal unavailable');
  });

  app.get('/api/facilities', (req, res) => res.json({ facilities, summary: summary(facilities) }));
  app.use(express.static(path.join(__dirname, 'public')));
  return app;
}

module.exports = { createApp, summary, facilities };
