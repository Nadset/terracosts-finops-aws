# Étape 1 : Build de l'application (Node.js)
FROM node:20-alpine AS build-stage

WORKDIR /app

# Installation des dépendances (optimisation du cache Docker)
COPY package*.json ./
RUN npm install

# Copie du code source et build
COPY . .
# On s'assure que le build génère bien les fichiers dans /app/dist
RUN npm run build

# --- Étape 2 : Production (Nginx) ---
FROM nginx:stable-alpine

# Suppression de la config par défaut de Nginx
RUN rm /etc/nginx/conf.d/default.conf

# Création d'une nouvelle configuration Nginx
# Cette config gère le routage SPA (React/Vite) et le proxy vers le backend
RUN echo 'server { \
    listen 80; \
    server_name localhost; \
    \
    location / { \
        root /usr/share/nginx/html; \
        index index.html; \
        try_files $uri $uri/ /index.html; \
    } \
    \
    # Redirection des appels API vers le container backend \
    location /api/ { \
        proxy_pass http://terracosts-finops-backend:8000/; \
        proxy_http_version 1.1; \
        proxy_set_header Upgrade $http_upgrade; \
        proxy_set_header Connection "upgrade"; \
        proxy_set_header Host $host; \
        proxy_set_header X-Real-IP $remote_addr; \
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for; \
        proxy_set_header X-Forwarded-Proto $scheme; \
    } \
}' > /etc/nginx/conf.d/default.conf

# Copie des fichiers buildés depuis l'étape précédente
COPY --from=build-stage /app/dist /usr/share/nginx/html

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
