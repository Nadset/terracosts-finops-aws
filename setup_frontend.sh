#!/bin/bash
set -e

FRONTEND_DIR="/opt/terracosts-finops/frontend"

echo "🔹 Reinitialisation du frontend Terracosts"

# 1️⃣ Aller dans le dossier frontend
cd $FRONTEND_DIR

# 2️⃣ Supprimer node_modules, package-lock.json et dist
echo "🧹 Nettoyage des anciens modules et builds..."
rm -rf node_modules package-lock.json dist

# 3️⃣ Créer un package.json propre
echo "📦 Création d'un package.json valide..."
cat > package.json <<'EOF'
{
  "name": "terracosts-frontend",
  "version": "1.0.0",
  "private": true,
  "scripts": {
    "dev": "vite --host",
    "build": "vite build",
    "preview": "vite preview",
    "tailwind:init": "node node_modules/tailwindcss/lib/cli.js init -p",
    "lint": "eslint src --ext .ts,.tsx",
    "format": "prettier --write src"
  },
  "dependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0"
  },
  "devDependencies": {
    "@vitejs/plugin-react": "^4.0.0",
    "autoprefixer": "^10.4.14",
    "eslint": "^8.52.0",
    "postcss": "^8.4.32",
    "prettier": "^3.0.0",
    "tailwindcss": "^3.3.3",
    "typescript": "^5.2.0",
    "vite": "^5.1.0"
  },
  "eslintConfig": {
    "extends": ["eslint:recommended", "plugin:react/recommended"],
    "settings": {
      "react": {
        "version": "detect"
      }
    },
    "env": {
      "browser": true,
      "es2021": true,
      "node": true
    }
  },
  "prettier": {
    "semi": true,
    "singleQuote": true,
    "printWidth": 100,
    "trailingComma": "es5"
  }
}
EOF

# 4️⃣ Réinstaller toutes les dépendances
echo "📥 Installation des dépendances..."
npm install

# 5️⃣ Initialiser Tailwind si nécessaire
echo "🎨 Initialisation de Tailwind CSS..."
node node_modules/tailwindcss/lib/cli.js init -p

# 6️⃣ Créer le fichier CSS principal pour Tailwind
echo "💾 Création du fichier src/index.css avec Tailwind..."
mkdir -p src
cat > src/index.css <<'EOF'
@tailwind base;
@tailwind components;
@tailwind utilities;

body {
  @apply bg-gray-50 text-gray-800 font-sans;
}
EOF

# 7️⃣ Lancer le frontend en dev
echo "🚀 Lancement du frontend..."
npm run dev

echo "✅ Frontend prêt sur http://localhost:5173/"

