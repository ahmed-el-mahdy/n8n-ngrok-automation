# 🚀 n8n Automation Setup with Nginx + Ngrok on Ubuntu Server

## 📘 Overview
This project sets up a complete **n8n automation platform** on an Ubuntu Minimal Server using **Docker Compose**.  
It integrates **Nginx**, **Ngrok**, and a smart **auto-update script** to maintain a working public URL for free Ngrok tunnels, while **preserving workflows and data** across updates.

---

## 🧩 Project Structure

```
/opt/n8n
├── backups/                 # Future backup directory for workflows or DB
├── certs/                   # Local SSL certificates
│   ├── localCA.crt
│   ├── localCA.key
│   ├── n8n.local.crt
│   ├── n8n.local.key
│   └── san.cnf
├── nginx/
│   └── conf.d/              # Custom Nginx configs
├── n8n_data/                # Persistent n8n workflows & SQLite DB
├── .env                     # Environment variables (secured)
├── docker-compose.yml       # Main Docker Compose configuration
├── update_ngrok_url.sh      # Auto-update script for ngrok URL
└── update_ngrok.log         # Script activity log
```

---

## ⚙️ Docker Services

### 1️⃣ **n8n**
- Container Name: `n8n`
- Image: `n8nio/n8n:latest`
- Port: `5678`
- Data Persistence: `/opt/n8n/n8n_data/`
- Uses `.env` file for credentials & Ngrok URL.

### 2️⃣ **Nginx**
- Reverse proxy and SSL termination.
- Mounts configuration from `/opt/n8n/nginx/conf.d`.
- Uses local certificates from `/opt/n8n/certs`.

### 3️⃣ **Ngrok**
- Provides a free, dynamic public HTTPS tunnel for n8n.
- Exposes port `4040` for the Ngrok API.
- Automatically updates URL using a Bash script.

---

## 🔐 Environment Variables

File: `.env`
```
N8N_BASIC_AUTH_ACTIVE=true
N8N_BASIC_AUTH_USER=admin
N8N_BASIC_AUTH_PASSWORD=Cisco@1234
NGROK_URL=https://your-generated-url.ngrok-free.dev
```

> 🔒 Sensitive credentials are separated here for safety, so they won’t be exposed in public repositories.

---

## 🧠 Auto Ngrok URL Updater

**File:** `/opt/n8n/update_ngrok_url.sh`

This script:
1. Fetches the current Ngrok public URL using the local API (`http://localhost:4040/api/tunnels`).
2. Updates `.env` with the new value of `NGROK_URL`.
3. Restarts the `n8n` container to apply the change automatically.
4. Logs each update in `/opt/n8n/update_ngrok.log`.

### Run manually:
```bash
sudo /opt/n8n/update_ngrok_url.sh
```

### Example output:
```
[2025-10-04T18:55:00Z] INFO: Fetching ngrok URL
[2025-10-04T18:55:00Z] INFO: Found: https://untumidly-vespine-latia.ngrok-free.dev
[2025-10-04T18:55:01Z] DONE: Updated NGROK_URL to https://untumidly-vespine-latia.ngrok-free.dev
```

---

## 🔄 Persistent Data
- The **`n8n_data/`** directory is mounted as a Docker volume.
- It stores all workflows, credentials, and SQLite DB files.
- You can safely rebuild or update containers without losing data.

---

## 🧰 Commands Cheat Sheet

| Action | Command |
|--------|----------|
| Stop all containers | `sudo docker compose down` |
| Pull latest images | `sudo docker compose pull` |
| Start all containers | `sudo docker compose up -d` |
| Check logs | `sudo docker logs n8n -f` |
| View Ngrok status | `curl -s http://localhost:4040/api/tunnels \| jq` |
| Run update script | `sudo /opt/n8n/update_ngrok_url.sh` |

---

## 🕒 Development Timeline

| Phase | Date | Description |
|-------|------|-------------|
| Project Start | **Oct 3, 2025** | Initial setup of n8n, Nginx, and Ngrok containers |
| Ngrok Fix | **Oct 4, 2025** | Fixed ngrok container restart loop |
| Auto-Sync Script | **Oct 4, 2025** | Created Bash script for auto Ngrok URL update |
| Data Persistence | **Oct 4, 2025** | Ensured n8n_data volume keeps all workflows |
| Documentation | **Oct 4, 2025** | Created README and final deployment guide |

---

## 🌍 Author
**Ahmed El-Mahdy**  
DevOps Engineer | Cloud & Automation Enthusiast  
[GitHub Profile](https://github.com/ahmed-el-mahdy)

---

## 🏁 Next Steps
- [ ] Upload the project to GitHub repository.  
- [ ] Configure a systemd service or cron job to run `update_ngrok_url.sh` every 30 minutes.  
- [ ] Extend Nginx configuration for production SSL (optional).  
- [ ] Add workflow export/import automation.
