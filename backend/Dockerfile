FROM python:3.12-slim

# 1. Installation des dépendances (WeasyPrint + jq + curl/unzip pour Terraform)
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    python3-dev \
    libpango-1.0-0 \
    libpangoft2-1.0-0 \
    libharfbuzz0b \
    libpangocairo-1.0-0 \
    libgdk-pixbuf-2.0-0 \
    libffi-dev \
    shared-mime-info \
    curl \
    ca-certificates \
    unzip \
    jq \
    && rm -rf /var/lib/apt/lists/*

# 2. Installation de Terraform via binaire direct (plus stable sur image slim)
# On télécharge la version 1.7.0 (très stable)
RUN curl -O https://releases.hashicorp.com/terraform/1.7.0/terraform_1.7.0_linux_amd64.zip \
    && unzip terraform_1.7.0_linux_amd64.zip \
    && mv terraform /usr/local/bin/ \
    && rm terraform_1.7.0_linux_amd64.zip

WORKDIR /app

# Copie et installation des dépendances Python
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copie du code
COPY . .

RUN mkdir -p /etc/cron.d && \
    echo "0 8 * * 1 root /usr/bin/python3 /app/scripts/run.sh >> /var/log/cron.log 2>&1" > /etc/cron.d/finops-cron && \
    chmod 0644 /etc/cron.d/finops-cron && \
    touch /var/log/cron.log

# Droits d'exécution
RUN chmod +x app/api.py

EXPOSE 8000

CMD ["sh", "-c", "cron && uvicorn app.api:app --host 0.0.0.0 --port 8000"]
#CMD ["uvicorn", "app.api:app", "--host", "0.0.0.0", "--port", "8000"]
