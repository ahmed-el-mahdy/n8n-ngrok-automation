#!/usr/bin/env bash
set -euo pipefail

# =============================
# 📌 CONFIGURATION VARIABLES
# =============================
ENV_FILE="/opt/n8n/.env"                 # مسار ملف البيئة الرئيسي
LOG_FILE="/opt/n8n/update_ngrok.log"    # ملف لتسجيل الأحداث والنتائج

# =============================
# 🧩 STEP 1: تأكد من تشغيل Docker و الـ Containers
# =============================
echo "[$(date -u +'%Y-%m-%dT%H:%M:%SZ')] INFO: Checking Docker service status..." | tee -a $LOG_FILE

if ! sudo systemctl is-active --quiet docker; then
  echo "[$(date -u +'%Y-%m-%dT%H:%M:%SZ')] INFO: Docker service not active. Starting it now..." | tee -a $LOG_FILE
  sudo systemctl start docker
fi

echo "[$(date -u +'%Y-%m-%dT%H:%M:%SZ')] INFO: Starting n8n stack (docker compose up -d)..." | tee -a $LOG_FILE
cd /opt/n8n
sudo docker compose up -d

# انتظر 15 ثانية قبل المتابعة للتأكد من أن الحاويات (containers) بدأت بالكامل
echo "[$(date -u +'%Y-%m-%dT%H:%M:%SZ')] INFO: Waiting 15 seconds for containers to stabilize..." | tee -a $LOG_FILE
sleep 8

# =============================
# 🧠 STEP 2: تأكد من وجود jq (مطلوب لتحليل JSON)
# =============================
if ! command -v jq >/dev/null 2>&1; then
  echo "[INFO] jq not found. Installing..." | tee -a $LOG_FILE
  sudo apt-get update -y && sudo apt-get install -y jq
fi

# =============================
# 🌐 STEP 3: جلب الـ ngrok public URL من الـ API المحلي
# =============================
echo "[$(date -u +'%Y-%m-%dT%H:%M:%SZ')] INFO: Fetching ngrok public URL..." | tee -a $LOG_FILE

NGROK_DOMAIN=$(curl -s http://127.0.0.1:4040/api/tunnels 2>/dev/null | jq -r '.tunnels[0].public_url // empty' || true)

if [ -z "$NGROK_DOMAIN" ]; then
  echo "[$(date -u +'%Y-%m-%dT%H:%M:%SZ')] ERROR: Could not fetch ngrok URL. Check if ngrok container is running." | tee -a $LOG_FILE
  exit 1
fi

echo "[$(date -u +'%Y-%m-%dT%H:%M:%SZ')] INFO: Found ngrok domain: $NGROK_DOMAIN" | tee -a $LOG_FILE

# =============================
# ⚙️ STEP 4: تحديث ملف البيئة .env بالقيمة الجديدة
# =============================
# تحديث NGROK_DOMAIN
if grep -q '^NGROK_DOMAIN=' "$ENV_FILE" 2>/dev/null; then
  sudo sed -i "s|^NGROK_DOMAIN=.*|NGROK_DOMAIN=$NGROK_DOMAIN|" "$ENV_FILE"
else
  echo "NGROK_DOMAIN=$NGROK_DOMAIN" | sudo tee -a "$ENV_FILE" >/dev/null
fi

# تحديث NGROK_URL (للدعم العكسي مع الإصدارات القديمة)
if grep -q '^NGROK_URL=' "$ENV_FILE" 2>/dev/null; then
  sudo sed -i "s|^NGROK_URL=.*|NGROK_URL=$NGROK_DOMAIN|" "$ENV_FILE"
else
  echo "NGROK_URL=$NGROK_DOMAIN" | sudo tee -a "$ENV_FILE" >/dev/null
fi

# =============================
# 🔁 STEP 5: إعادة تشغيل n8n لتطبيق التغييرات
# =============================
echo "[$(date -u +'%Y-%m-%dT%H:%M:%SZ')] INFO: Restarting n8n container..." | tee -a $LOG_FILE
sudo docker compose restart n8n

# =============================
# ✅ STEP 6: تأكيد النجاح
# =============================
echo "[$(date -u +'%Y-%m-%dT%H:%M:%SZ')] DONE: Updated NGROK_DOMAIN to $NGROK_DOMAIN and restarted n8n successfully." | tee -a $LOG_FILE

