const { Client, GatewayIntentBits, ActivityType } = require('discord.js');
const fs = require('fs');

const TOKEN = fs.readFileSync('./token.txt', 'utf8').trim();
const config = JSON.parse(fs.readFileSync('./config.json', 'utf8'));

const client = new Client({
  intents: [
    GatewayIntentBits.Guilds
  ]
});

client.once('ready', () => {
  console.log('========================================');
  console.log('         SANTOS.COM.BR');
  console.log('========================================');
  console.log('Rich Presence ativo');
  console.log('Conta: ' + client.user.tag);
  console.log('Apenas feche o terminal para parar');
  console.log('========================================');

  function atualizar() {
    client.user.setPresence({
      activities: [{
        name: config.name,
        type: ActivityType.Streaming,
        url: config.url,
        details: config.details,
        state: config.button1,
        assets: {
          large_image: config.image,
          large_text: config.name
        },
        buttons: [
          { label: config.button1, url: config.url }
        ]
      }],
      status: 'dnd'
    });
    console.log('[SANTOS.COM.BR] Presença atualizada');
  }

  atualizar();
  setInterval(atualizar, 15000);
});

client.login(TOKEN).catch(err => {
  console.log('Erro ao logar: ' + err.message);
  process.exit(1);
});

process.on('uncaughtException', (err) => {
  console.log('Erro: ' + err.message);
});

process.on('unhandledRejection', (err) => {
  console.log('Erro: ' + err);
});

process.on('SIGINT', () => {
  console.log('\nEncerrando SANTOS.COM.BR...');
  client.destroy();
  process.exit(0);
});
