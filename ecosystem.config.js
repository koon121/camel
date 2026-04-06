module.exports = {
  apps: [{
    name: 'halawa-api',
    cwd: '/var/www/halawa-store/server',
    script: './node_modules/.bin/ts-node-dev',
    args: '--respawn --transpile-only src/index.ts',
    env: { NODE_ENV: 'production', PORT: 3001 }
  }]
};
