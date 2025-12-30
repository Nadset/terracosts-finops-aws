#!/bin/bash
# Chemin vers le dossier racine du projet
PROJECT_DIR="/home/terracost/finops-aws"

cd $PROJECT_DIR/scripts
CrExecLog="cron_execution_$(date +\%Y\%m\%d).log"

# Exécution du scan (on redirige les logs vers un fichier pour audit)
$(date +\%Y\%m\%d)
./run.sh >> $PROJECT_DIR/data/${CrExecLog} 2>&1

echo "Scan automatique terminé le $(date)" >> $PROJECT_DIR/data/${CrExecLog}
