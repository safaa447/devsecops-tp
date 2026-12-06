
FROM python:3.13-slim

WORKDIR /app

# Mise à jour du système
RUN apt-get update && apt-get upgrade -y \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .

# Installer les dépendances de l'application
RUN python -m pip install --no-cache-dir --upgrade pip \
    && python -m pip install --no-cache-dir -r requirements.txt

# Mettre setuptools à jour APRÈS les dépendances
RUN python -m pip install --no-cache-dir --upgrade pip \
    && python -m pip install --no-cache-dir -r requirements.txt \
    && python -m pip install --no-cache-dir --upgrade "setuptools>=78.1.1" \
    && python -m pip show setuptools \
    && python -m pip check \
    && rm -f /usr/local/lib/python3.13/site-packages/pip/_vendor/bom.cdx.json

# Copier le code source
COPY src/ src/

EXPOSE 5000

CMD ["python", "src/app.py"]
