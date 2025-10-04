# Setup & Test Guide

## Prerequisites
- Ubuntu server with Docker & docker-compose
- Place project at: /opt/n8n

## Startup (clean)
1. cd /opt/n8n
2. sudo docker compose down -v --remove-orphans
3. sudo docker compose pull
4. sudo docker compose up -d

## Check
- docker ps
- curl -s http://localhost:4040/api/tunnels | jq

## Auto-update script
- Script path: /opt/n8n/update_ngrok_url.sh
- Cron: */10 * * * * /opt/n8n/update_ngrok_url.sh >> /opt/n8n/update_ngrok.log 2>&1

## Backup
- Manual backup: sudo cp -r /opt/n8n/n8n_data /opt/n8n/backups/n8n_data_$(date +%F_%H-%M)

