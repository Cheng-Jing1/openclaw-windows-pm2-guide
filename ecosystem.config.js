module.exports = {
  apps: [{
    name: 'openclaw',
    script: 'C:\\Users\\HP\\AppData\\Roaming\\npm\\node_modules\\openclaw\\openclaw.mjs',
    args: ['gateway', 'run'],
    cwd: 'C:\\Users\\HP\\.openclaw',
    log_date_format: 'YYYY-MM-DD HH:mm:ss Z',
    autorestart: true,
    max_restarts: 10,
    min_uptime: '30s',
    error_file: 'C:\\Users\\HP\\.openclaw\\logs\\pm2-error.log',
    out_file: 'C:\\Users\\HP\\.openclaw\\logs\\pm2-out.log',
    merge_logs: true,
    exec_mode: 'fork',
    env: {
      NODE_ENV: 'production'
    }
  }]
}
