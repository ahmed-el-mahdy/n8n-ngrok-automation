#!/usr/bin/env bash
set -euo pipefail

ENV_FILE="/opt/n8n/.env"
LOG_FILE="/opt/n8n/update_ngrok.log"

# Ensure jq is installed
if ! command -v jq >/dev/null 2>&1; then
  echo "[INFO] jq not found. Installing..."
  sudo apt-get update -y && sudo apt-get install -y jq
fi

echo "[$(date -u +'%Y-%m-%dT%H:%M:%SZ')] INFO: Fetching ngrok URL" | tee -a $LOG_FILE

NGROK_URL=$(curl -s http://127.0.0.1:4040/api/tunnels 2>/dev/null | jq -r '.tunnels[0].public_url // empty' || true)

if [ -z "$NGROK_URL" ]; then
  echo "[$(date -u +'%Y-%m-%dT%H:%M:%SZ')] ERROR: Couldn't fetch ngrok URL." | tee -a $LOG_FILE
  exit 1
fi

echo "[$(date -u +'%Y-%m-%dT%H:%M:%SZ')] INFO: Found: $NGROK_URL" | tee -a $LOG_FILE

# Update or add NGROK_URL in .env
if grep -q '^NGROK_URL=' "$ENV_FILE" 2>/dev/null; then
  sudo sed -i "s|^NGROK_URL=.*|NGROK_URL=$NGROK_URL|" "$ENV_FILE"
else
  echo "NGROK_URL=$NGROK_URL" | sudo tee -a "$ENV_FILE" >/dev/null
fi

# Restart n8n service safely
cd /opt/n8n
sudo docker compose restart n8n

echo "[$(date -u +'%Y-%m-%dT%H:%M:%SZ')] DONE: Updated NGROK_URL to $NGROK_URL" | tee -a $LOG_FILE
