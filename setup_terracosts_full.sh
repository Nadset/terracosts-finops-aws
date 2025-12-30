#!/bin/bash
set -e

BASE_DIR="/opt/terracosts-finops"

echo "🔹 Nettoyage des anciens containers, volumes et réseaux Terracosts..."

docker ps -a --filter "name=terracosts" --format "{{.ID}}" | xargs -r docker stop
docker ps -a --filter "name=terracosts" --format "{{.ID}}" | xargs -r docker rm
docker volume ls --filter "name=terracosts" --format "{{.Name}}" | xargs -r docker volume rm
docker network ls --filter "name=terracosts" --format "{{.ID}}" | xargs -r docker network rm

echo "🔹 Création de l'arborescence des dossiers..."
mkdir -p $BASE_DIR/backend/app
mkdir -p $BASE_DIR/frontend/src
mkdir -p $BASE_DIR/nginx
mkdir -p $BASE_DIR/inventory

echo "🔹 Création des Dockerfiles..."

# Backend Dockerfile
cat > $BASE_DIR/backend/Dockerfile << 'EOF'
FROM python:3.11-slim
WORKDIR /app
COPY ./app /app/app
COPY requirements.txt /app/
RUN pip install --no-cache-dir -r requirements.txt
CMD ["uvicorn", "app.api:app", "--host", "0.0.0.0", "--port", "8000"]
EOF

# Frontend Dockerfile
cat > $BASE_DIR/frontend/Dockerfile << 'EOF'
FROM node:20
WORKDIR /app
COPY ./src /app/src
COPY package.json /app/
RUN npm install
CMD ["npm", "run", "dev", "--", "--host"]
EOF

echo "🔹 Création des fichiers de test..."

# Backend FastAPI minimal
cat > $BASE_DIR/backend/app/api.py << 'EOF'
from fastapi import FastAPI
import json
import os

app = FastAPI()
INVENTORY_DIR = "/data"

def read_json(filename):
    path = os.path.join(INVENTORY_DIR, filename)
    if os.path.exists(path):
        with open(path) as f:
            return json.load(f)
    return {}

@app.get("/api/score")
def get_score():
    return read_json("score.json")
EOF

# Backend requirements
cat > $BASE_DIR/backend/requirements.txt << 'EOF'
fastapi
uvicorn
EOF

# Frontend package.json avec build
cat > $BASE_DIR/frontend/package.json << 'EOF'
{
  "name": "frontend",
  "version": "0.0.0",
  "private": true,
  "scripts": {
    "dev": "vite --host",
    "build": "vite build",
    "preview": "vite preview"
  },
  "dependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0"
  },
  "devDependencies": {
    "vite": "^4.3.9",
    "@vitejs/plugin-react": "^4.0.0"
  }
}
EOF

# Frontend src/main.tsx
cat > $BASE_DIR/frontend/src/main.tsx << 'EOF'
import React from "react";
import ReactDOM from "react-dom/client";

function App() {
  return <h1>Terracosts FinOps - Frontend</h1>;
}

ReactDOM.createRoot(document.getElementById("root")!).render(<App />);
EOF

# Inventory JSON de test
cat > $BASE_DIR/inventory/score.json << 'EOF'
{
  "total_ec2": 2,
  "stopped_ec2": 0,
  "untagged_ec2": 0,
  "total_rds": 1,
  "untagged_rds": 0,
  "finops_score": 100
}
EOF

echo "🔹 Création du fichier Nginx pour reverse proxy..."
cat > $BASE_DIR/nginx/default.conf << 'EOF'
server {
    listen 80;

    server_name localhost;

    # Frontend React
    root /usr/share/nginx/html;
    index index.html;

    location / {
        try_files $uri /index.html;
    }

    # API Backend
    location /api/ {
        proxy_pass http://backend:8000/api/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    access_log /var/log/nginx/access.log;
    error_log /var/log/nginx/error.log;
}
EOF

echo "🔹 Création du docker-compose.yml..."
cat > $BASE_DIR/docker-compose.yml << 'EOF'
version: "3.9"

services:
  backend:
    build: ./backend
    container_name: terracosts-finops-backend
    volumes:
      - ./inventory:/data
    ports:
      - "8000:8000"

  frontend:
    build: ./frontend
    container_name: terracosts-finops-frontend
    ports:
      - "5173:5173"

  nginx:
    image: nginx:alpine
    container_name: terracosts-finops-nginx
    ports:
      - "80:80"
    volumes:
      - ./frontend/dist:/usr/share/nginx/html
      - ./nginx/default.conf:/etc/nginx/conf.d/default.conf
    depends_on:
      - backend
      - frontend
EOF

echo "🔹 Build frontend React..."
cd $BASE_DIR/frontend
npm install
npm run build

echo "🔹 Lancement du stack Terracosts FinOps..."
cd $BASE_DIR
docker compose up -d --build

echo "✅ Installation terminée !"
echo "Frontend → http://localhost/"
echo "Backend API → http://localhost/api/score"

