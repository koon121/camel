# 🏗️ بنّاء — Mobile Builder

A production-ready MVP mobile browser app for creating, building, and running
full-stack projects (React + FastAPI) in isolated Docker containers, with an
Arabic-first AI assistant.

## Features

- **Terminal Interface** — Create, build, run, and manage projects via commands
- **Live Browser Preview** — View running projects in an embedded iframe
- **AI Assistant (بنّاء)** — Summarize, generate code, and explain code (Arabic-first, switchable to English)
- **Docker Isolation** — Each project runs in its own container with resource limits
- **Mobile-First UI** — Dark theme, RTL Arabic support, responsive design
- **Project Templates** — React + FastAPI starter template included

---

## Architecture

```
┌─────────────────────────────────────────────┐
│           Mobile Browser (Frontend)          │
│  ┌──────────┬──────────┬──────────────────┐  │
│  │ Terminal  │ Browser  │  AI Assistant    │  │
│  │ (cmds)   │ (iframe) │  (chat)          │  │
│  └──────────┴──────────┴──────────────────┘  │
│              ↕ HTTP API                       │
├─────────────────────────────────────────────┤
│           FastAPI Backend (Python)            │
│  ┌──────────┬──────────┬──────────────────┐  │
│  │ Projects │ Docker   │  AI Service      │  │
│  │ Service  │ Service  │  (OpenAI)        │  │
│  └──────────┴──────────┴──────────────────┘  │
│              ↕ Docker API                     │
├─────────────────────────────────────────────┤
│           Docker Engine                       │
│  ┌──────────────────────────────────────────┐ │
│  │ Project Container 1 (React + FastAPI)    │ │
│  │ Project Container 2 (React + FastAPI)    │ │
│  │ ...                                      │ │
│  └──────────────────────────────────────────┘ │
└─────────────────────────────────────────────┘
```

---

## Quick Start (Local Development)

### Prerequisites

- Python 3.10+
- Docker & Docker Compose
- OpenAI API key (for AI features)

### 1. Install Dependencies

```bash
cd apps/mobile_builder
pip install -r backend/requirements.txt
```

### 2. Configure Environment

```bash
cp backend/.env.example backend/.env
# Edit backend/.env and set your OPENAI_API_KEY
```

### 3. Run the Backend

```bash
cd apps/mobile_builder
python -m uvicorn backend.main:app --host 0.0.0.0 --port 8000 --reload
```

### 4. Open the App

Open your mobile browser and navigate to:
```
http://localhost:8000
```

---

## Deployment on Hostinger VPS

### 1. SSH into your VPS

```bash
ssh root@your-vps-ip
```

### 2. Install Docker

```bash
curl -fsSL https://get.docker.com | sh
systemctl enable docker
systemctl start docker
```

### 3. Clone and Deploy

```bash
git clone <your-repo-url>
cd <repo>/apps/mobile_builder/docker

# Configure environment
cp ../backend/.env.example .env
nano .env  # Set OPENAI_API_KEY and other settings

# Build and start
docker compose up -d --build
```

### 4. Configure Firewall

```bash
# Allow HTTP traffic
ufw allow 8000/tcp

# For project previews (ports 9000-9100)
ufw allow 9000:9100/tcp
```

### 5. Access the App

Open on your phone:
```
http://your-vps-ip:8000
```

### Optional: HTTPS with Nginx

```bash
apt install nginx certbot python3-certbot-nginx

# Configure nginx as reverse proxy
cat > /etc/nginx/sites-available/bannaa << 'EOF'
server {
    listen 80;
    server_name your-domain.com;

    location / {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF

ln -s /etc/nginx/sites-available/bannaa /etc/nginx/sites-enabled/
nginx -t && systemctl reload nginx

# Get SSL certificate
certbot --nginx -d your-domain.com
```

---

## API Reference

### Projects

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/projects/create` | Create a new project |
| POST | `/api/projects/build` | Build project Docker images |
| POST | `/api/projects/run` | Start project containers |
| POST | `/api/projects/stop` | Stop project containers |
| GET | `/api/projects/list` | List all projects |
| POST | `/api/projects/delete` | Delete a project |
| POST | `/api/projects/exec` | Execute command in container |

### AI Assistant

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/ai/summarize` | Summarize content |
| POST | `/api/ai/generate` | Generate code |
| POST | `/api/ai/explain` | Explain code |

### Health

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/health` | Health check |

---

## Terminal Commands

```
project create <name>  — Create a new project from template
project build <name>   — Build Docker images for the project
project run <name>     — Start the project containers
project stop <name>    — Stop the project containers
project list           — List all projects
project delete <name>  — Delete a project and its files
exec <command>         — Execute a sandboxed command
clear                  — Clear terminal screen
help                   — Show available commands
lang <ar|en>           — Switch language
```

---

## AI Assistant Usage

The AI assistant (بنّاء / Bannaa) supports three modes:

1. **Generate Code** — Describe what you need, get working code
2. **Summarize** — Paste content to get a concise summary
3. **Explain Code** — Paste code to get a clear explanation

The assistant defaults to Arabic but can be switched to English via the
language toggle or the `lang en` terminal command.

### Running AI with API Key

1. Get an API key from [OpenAI Platform](https://platform.openai.com/api-keys)
2. Set it in your `.env` file:
   ```
   OPENAI_API_KEY="sk-your-key-here"
   ```
3. Optionally change the model:
   ```
   OPENAI_MODEL="gpt-4o-mini"  # or gpt-4o, gpt-3.5-turbo
   ```

---

## Security

- **API Key Protection** — OpenAI key is stored server-side only, never exposed to frontend
- **Container Isolation** — Each project runs in its own Docker container
- **Resource Limits** — 512MB RAM, 50% CPU per container
- **Execution Timeout** — Commands timeout after 10 seconds
- **Network Isolation** — Project containers use internal Docker networks
- **Command Sandboxing** — Only whitelisted commands allowed in sandbox mode

---

## Project Structure

```
apps/mobile_builder/
├── README.md                          # This file
├── backend/
│   ├── __init__.py
│   ├── main.py                        # FastAPI entry point
│   ├── config.py                      # Settings & configuration
│   ├── requirements.txt               # Python dependencies
│   ├── .env.example                   # Environment template
│   ├── routers/
│   │   ├── __init__.py
│   │   ├── projects.py                # Project CRUD endpoints
│   │   └── ai.py                      # AI assistant endpoints
│   ├── services/
│   │   ├── __init__.py
│   │   ├── project_service.py         # Project lifecycle
│   │   ├── docker_service.py          # Docker management
│   │   └── ai_service.py             # OpenAI integration
│   ├── models/
│   │   ├── __init__.py
│   │   └── schemas.py                 # Pydantic models
│   └── templates/
│       └── react_fastapi/             # Project template
│           ├── frontend/              # React app
│           ├── backend/               # FastAPI app
│           ├── Dockerfile.frontend
│           ├── Dockerfile.backend
│           └── docker-compose.yml
├── frontend/
│   ├── index.html                     # Mobile web app
│   ├── css/
│   │   └── styles.css                 # Dark theme + RTL
│   └── js/
│       ├── app.js                     # Main app + API client
│       ├── terminal.js                # Terminal emulator
│       ├── browser.js                 # Live preview
│       ├── ai.js                      # AI chat interface
│       └── i18n.js                    # Arabic/English i18n
└── docker/
    ├── Dockerfile.backend             # Production Dockerfile
    └── docker-compose.yml             # Deployment compose
```

---

## License

Apache-2.0 — See [LICENSE](../../LICENSE) for details.
