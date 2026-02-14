# Hostinger VPS Deployment

1. **Install dependencies**
   ```bash
   sudo apt update && sudo apt install -y docker.io docker-compose-plugin git python3-pip
   ```
2. **Clone repo and set env**
   ```bash
   git clone <repo>
   cd repo/mvp/backend
   cp .env.example .env
   # edit .env with OpenAI key
   ```
3. **Start API service**
   ```bash
   docker compose up -d --build
   ```
4. **Expose ports**
   - Ensure firewall opens `8080` for API and per-project ports like `3001`, `8081`.
5. **Project lifecycle via API**
   - `POST /projects/create {"name":"demo"}`
   - `POST /projects/build {"name":"demo"}`
   - `POST /projects/run {"name":"demo"}` (exposes as defined in template's compose)
6. **Flutter app config**
   - Update `_apiBase` and WebView URL in `lib/main.dart` to VPS IP.
7. **Security**
   - Keep `.env` private, never commit keys.
   - Limit Docker socket permissions if needed.
