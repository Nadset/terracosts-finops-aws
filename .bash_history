rm -f *
cd ../scripts/
./run.sh
vi run.sh
vi run.sh
rm -f ../data/*
./run.sh
cd backend/
ls
cat test_flow.py 
ls
set -o vi
cd ..
pwd
tar -cvf SAVE_20251222.tar .
cd frontend/
ls
mkdir BKP
mv * BKP
ls
vi Dashboard.tsx
mkdir app
cd app
ls
cd ..
rm -rf app
cd ../frontend/
ls
cd ../backend/
ls
cd app
vi api.py
cd ../
cd ../frontend/
ls
vi FinOpsGauge.tsx
ls
# 1. Création de la structure des dossiers
mkdir -p src/{assets,components,hooks,services,types}
# 2. Création des fichiers vides de base
touch src/assets/.gitkeep
touch src/hooks/.gitkeep
touch src/types/index.ts
# 3. Création du service API
cat <<EOF > src/services/api.ts
const API_BASE_URL = 'http://localhost:8000';

export const finopsService = {
  getScore: async () => {
    const response = await fetch(\`\${API_BASE_URL}/api/score\`);
    if (!response.ok) throw new Error('Erreur réseau');
    return response.json();
  },
  sendReport: async () => {
    const response = await fetch(\`\${API_BASE_URL}/api/send-report\`, { method: 'POST' });
    return response.json();
  }
};
EOF

# 4. Création du composant Jauge (le code qu'on a vu ensemble)
cat <<EOF > src/components/FinOpsGauge.tsx
import React from 'react';
import { ShieldCheck, AlertTriangle } from 'lucide-react';

interface GaugeProps {
  score: number;
  grade: string;
}

export const FinOpsGauge = ({ score, grade }: GaugeProps) => {
  const getColor = (s: number) => {
    if (s < 50) return 'text-red-500';
    if (s < 80) return 'text-orange-500';
    return 'text-green-500';
  };

  const colorClass = getColor(score);
  const strokeDashoffset = 364.4 - (364.4 * (score || 0)) / 100;

  return (
    <div className="flex flex-col items-center p-6 bg-white rounded-xl shadow-lg border border-gray-100">
      <div className="relative flex items-center justify-center">
        <svg className="w-32 h-32">
          <circle cx="64" cy="64" r="58" fill="transparent" stroke="#e2e8f0" strokeWidth="8" />
          <circle
            cx="64" cy="64" r="58" fill="transparent" stroke="currentColor"
            strokeWidth="8" strokeDasharray="364.4"
            style={{ strokeDashoffset, transition: 'stroke-dashoffset 1s ease-out' }}
            strokeLinecap="round" className={colorClass}
          />
        </svg>
        <div className="absolute inset-0 flex flex-col items-center justify-center">
          <span className={\`text-3xl font-bold \${colorClass}\`}>{score}</span>
          <span className="text-xs text-gray-400 uppercase font-semibold">Score</span>
        </div>
      </div>
      <div className="mt-4 flex items-center gap-2">
        {score < 50 ? <AlertTriangle className="text-red-500" /> : <ShieldCheck className="text-green-500" />}
        <span className="text-lg font-medium text-gray-700">Grade : {grade}</span>
      </div>
    </div>
  );
};
EOF

echo "✅ Arborescence créée avec succès dans /src"
ls
cd src
ls
cd ..
ls
find . -name FinOpsGauge.tsx
diff FinOpsGauge.tsx ./src/components/FinOpsGauge.tsx
ls
rm -f FinOpsGauge.tsx
mv Dashboard.tsx src/components/
ls
rm -f FinOpsGauge.tsx
vi src/components/Dashboard.tsx 
vi src/App.tsx
ls
ls src/*
vi src/App.tsx
cd src
ls
cd ..
ls
vi tailwind.config.js
vi src/index.css
cd src
ls
cd ..
vi src/index.css
mkdir public
touch public/favicon.ico
cd src
ls
cd ..
ls
vi package.json
vi index.html
vi vite.config.ts
vi tsconfig.json
npm install
cd src
ls
vi src/main.tsx
cd ..
ls
vi src/main.tsx
npm install
npm run dev
vi tsconfig.node.json
find . -name node_modules
# Supprime le cache de build de Vite
rm -rf node_modules/.vite
# Relance le serveur
npm run dev
set -o vi
cd *aws
cd ..
vi docker-compose.yml 
docker compose up -d --build finops-aws
docker logs -f terracosts-finops-aws
cd backend/
ls
pyhton3 
docker exec -it terracosts-finops-aws python3 test_flow.py
ln test_flow.py ../finops-aws
cd ../*aws
docker exec -it terracosts-finops-aws python3 test_flow.py
ls
pwd
docker exec -it terracosts-finops-aws python3 ./test_flow.py
rm -f test_flow.py
ls
cd ../backend/
ls
python3 test_flow.py
cp test_flow.py ../finops-aws/scripts/envoi_mail.py
cd ../finops-aws/scripts/
vi run.sh
cd ..
cd ..
cd -
cd scripts/
ls
vi envoi_mail.py 
cd ..
cd ..
cat docker-compose.yml 
cd *aws
cd scripts/
vi envoi_mail.py 
cd ..
cd ..
docker compose up -d --build finops-aws
docker exec -it terracosts-finops-aws bash scripts/run.sh
docker exec -it terracosts-finops-aws sh
bash ./run.sh
bash run.sh
./run.sh
exit
cd *aws
ls
ls -iaf
cat .aws
cd .aws
ls
ca credentials 
cat credentials 
cd .;
cd ..
cd ..
cat docker-compose.yml
set -o vi
docker compose build backend frontend && docker compose up -d
vi docker-compose.yml
docker compose build backend frontend && docker compose up -d
vi docker-compose.yml
docker compose down
docker compose build --no-cache
docker compose up -d
pwd
docker -ps
docker ps
docker logs -f nginx:latest 
docker logs -f nginx 
docker compose down
docker compose up -d
docker logs -f terracost-nginx-1 
vi docker-compose.yml
docker logs -f nginx 
docker logs -f terracost-nginx-1 
docker compose stop terracost-nginx-1 
docker compose stop terracost-nginx-1 
set -o vi
docker compose down
pwd
vi docker-compose.yml
docker compose down
vi docker-compose.yml
docker compose up -d backend frontend
docker logs -f backend 
docker logs -f terracosts-finops-backend 
docker logs -f terracosts-finops-backend 
docker compose down
docker logs -f terracosts-finops-backend 
cd backend/app
vi api.py
sudo pkill -f terraform
sudo pkill -f run.sh
cd ../../frontend/
cd src
cd components/
vi Dashboard.tsx
cat Dashboard.tsx
vi Dashboard.tsx
cd ..
cd ..
cd ..
find . -name ".terraform.tfstate.lock.info" -delete
# 1. Tuer les processus Terraform qui tournent peut-être encore en secret
sudo pkill -f terraform
sudo pkill -f run.sh
# 2. Reconstruire et relancer tout le système
docker compose build backend frontend
docker compose up -d
cp docker-compose.yml
cp docker-compose.yml docker-compose.yml_BKP
vi docker-compose.yml
docker compose build backend frontend
docker compose up -d
docker logs -f terracosts-finops-backend 
set -o vi
cd *aws
cd scripts/
ls
rm -f envoi_mail.py_BKP tagging.sh_BKP waste.sh_BKP
rm -f run.sh_BKP
ls
cat run.sh 
cp run.sh 
cp run.sh test.sh
chmod 777 test.sh 
vi test.sh 
ls
./test.sh
cd ..
cd scripts/
vi test.sh 
./test.sh 
cd *aws
cd scripts/
ls
cat test.sh
cat run.sh 
ls
cd ../data
ls -ltr
cat tf_outputs_raw.json
cat tf_outputs_raw.json_bkp
cd ../scripts/
ls
cp waste.sh waste.sh_BKP
vi waste.sh
cp tagging.sh tagging.sh_BKP
vi tagging.sh
vi run.sh 
cp score.sh score.sh_BKP
vi score.sh
vi run.sh
cp run.sh run.sh_BKP
vi run.sh
S=$PWD
cd ..
cd ../frontend/
cd src
cd components/
ls
C=$PWD
cat Dashboard.tsx Dashboard.tsx_BP
set -o vi
cp Dashboard.tsx Dashboard.tsx_BKP
cat Dashboard.tsx
vi Dashboard.tsx
cd $S
pwd
cd ../../..
cd
cd backend/
cd app/
cp api.py api.py_BKP
vi api.py
cd $S
vi waste.sh
vi tagging.sh
ls score.sh*
ls -l score.sh*
vi score.sh
ls -l
cd ../..
# Exemple de commande pour forcer la prise en compte des changements
docker-compose up --build
docker compose up --build
docker compose down
docker compose up --build
docker compose up --build
cd $S
vi waste.sh
vi tagging.sh
vi waste.sh
vi score.sh
cd ../../
pwd
docker compose up --build
##########################################################
docker compose up --build
cd $S
cp envoi_mail.py envoi_mail.py_BKP
vi envoi_mail.py
cd ../
vi Dockerfile 
cd ..
vi docker-compose.yml
cp docker-compose.yml docker-compose.yml_BKP
vi docker-compose.yml
vi docker-compose.yml
vi docker-compose.yml
docker compose up --build
vi docker-compose.yml
docker compose up --build
docker compose up -d --build
cd $S
vi envoi_mail.py
cd ../..//
cd backend/
cd app
vi api.py
cat api.py
##########################
cat api.py
vi api.py
docker exec -it terracosts-finops-postgres psql -U terracosts -d terracosts
docker restart terracosts-finops-backend
docker exec -it terracosts-finops-aws bash
docker ps
docker exec -it terracosts-finops-backend bash
cd $S
vi envoi_mail.py
docker exec -it terracosts-finops-backend bash
docker ps
docker terracosts-finops-postgres bash
docker exec -it terracosts-finops-postgres psql -U terracosts -d terracosts
docker logs -f terracosts-finops-backend 
cd $S
vi run.sh
cat run.sh
vi run.sh
cd ..
cd ..
docker compose up -d --build
docker logs -f terracosts-finops-backend 
cd backend/
cd app
##############
cat api.py
vi api.py
cd ..
cd ..
docker compose up -d --build
docker logs -f terracosts-finops-backend 
cd backend/scripts/
ls
cd ../
cd app
vi api.py
APP=$PWD
cd 
docker compose up -d --build
docker logs -f terracosts-finops-backend 
cd frontend/
cd scr
ls
cd src
ls
cd components/
ls
cat Dashboard.tsx
vi Dashboard.tsx
cd $S
vi run.sh
./run.sh
vi envoi_mail.py
cat envoi_mail.py
vi envoi_mail.py
./run.sh
cd ..
cd ..
docker compose up -d --build
docker logs -f terracosts-finops-backend 
cd $S
vi envoi_mail.py
cd ..
cat data/final_score.json
cd $S
vi envoi_mail.py
cd
docker compose up -d --build
docker logs -f terracosts-finops-backend 
cd *aws
vi cron_finops.sh
chmod +x /home/terracost/finops-aws/cron_finops.sh
crontab -e
crontab -l
vi /home/terracost/finops-aws/cron_finops.sh 
M=$(date +\%Y\%m\%d)
echo $M
cd ../..
cd 
cd frontend/
cd src
ls
cd $C
vi Dashboard.tsx
cat Dashboard.tsx
vi Dashboard.tsx
cd ../../
cd ../backend/
ls
cd terraform/
ls
ls
cd ../data
ls -ltr
cd $S
./run.sh
cd -
ls -ltr
date
cd ..
ls
cd scripts/
ls
cd ..
rm -f scripts/
rm -rf scripts/
ls
pwd
docker exec -it terracosts-finops-backend bash
rm -rf SAVE
ls
rm -rf Dockerfile_BKP Nader
cd terraform
exit
set -o vi
ls
docker exec -it terracosts-finops-postgres psql -U terracosts -d terracosts
ls
