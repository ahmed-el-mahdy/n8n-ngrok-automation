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
N8N_BASIC_AUTH_PASSWORD=<set-privately-not-in-git>
NGROK_URL=https://your-generated-url.ngrok-free.dev
```

> Keep real values in protected local/secret storage and verify Git ignore rules. Removing a literal from this README does not erase history or rotate a live credential; rotate any real value that was previously published.

## Source-Verified Architecture and Operations

Reviewed 30 October 2026 against the Compose file and `update_ngrok_url.sh`. This is a personal automation example, not a hardened public production service.

```mermaid
flowchart LR
	Browser["Browser"] --> Tunnel["ngrok HTTPS endpoint"]
	Tunnel --> Nginx["Nginx reverse proxy"]
	Nginx --> N8N["n8n service"]
	N8N --> Data["Persistent n8n data volume"]
	Updater["URL update script"] --> API["Local ngrok management API"]
	API --> Updater
	Updater --> Environment["Private environment values"]
	Environment --> Restart["Controlled n8n restart"]
```

The source publishes n8n, proxy and ngrok-management ports, uses `latest` images and depends on private Nginx/certificate configuration. Review binding/firewall, supported authentication, TLS ownership, version pins, persistence and restore before exposing it. An old `N8N_BASIC_AUTH_*` variable is not proof that the selected n8n image enforces that authentication.

`update_ngrok_url.sh` starts the stack, reads tunnel metadata, changes environment values and restarts n8n. It is not a read-only health check; schedule or run it only with the intended working directory and downtime understood. Validate with `bash -n update_ngrok_url.sh` and inspect a private Compose render without publishing its expanded values.

Personal work reference: [career/project index](https://github.com/ahmed-el-mahdy/Career-Advance#personal-repository-reference-map). Demonstrated scope is container operations, persistence and dynamic endpoint configuration, not measured production uptime or security certification.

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

