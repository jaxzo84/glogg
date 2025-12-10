module.exports = {
apps: [{
name: 'glogg-app',
script: './server.js',
cwd: __dirname + '/../app',
instances: 1,
exec_mode: 'fork',
env_production: {
NODE_ENV: 'production'
}
}]
};