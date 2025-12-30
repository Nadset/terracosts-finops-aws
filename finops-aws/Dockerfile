FROM python:3.11-alpine

# 1. Outils de base essentiels
RUN apk add --no-cache bash curl jq git unzip

# 2. Installation manuelle de Terraform (Stable et Garanti)
# On télécharge, on décompresse et on nettoie en une seule couche
RUN curl -sLO https://releases.hashicorp.com/terraform/1.7.0/terraform_1.7.0_linux_amd64.zip \
    && unzip terraform_1.7.0_linux_amd64.zip \
    && mv terraform /usr/local/bin/ \
    && rm terraform_1.7.0_linux_amd64.zip

# 3. Configuration de l'utilisateur et du dossier
RUN adduser -D terracost
WORKDIR /home/terracost/finops-aws

# Copie des fichiers avec les bons droits
COPY --chown=terracost:terracost . .

# Droits d'exécution récursifs pour les scripts .sh
USER root
RUN find . -name "*.sh" -exec chmod +x {} +

USER terracost

# Dépendances Python
RUN pip install --no-cache-dir requests boto3 pyyaml

# On s'assure que les binaires locaux sont dans le PATH
ENV PATH="/home/terracost/.local/bin:${PATH}"

# Lancement du script principal
CMD ["/bin/bash", "run.sh"]
