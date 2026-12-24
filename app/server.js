const { createApp } = require('./app');

const port = process.env.PORT || 3000;
const version = process.env.APP_VERSION || 'dev';
const broken = process.env.BREAK_APP === 'true';

createApp({ version, broken }).listen(port, () =>
  console.log(JSON.stringify({ level: 'info', event: 'startup', version, port })));
