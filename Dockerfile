
FROM python:3.13-slim

WORKDIR /app

# Mise à jour du système
RUN apt-get update && apt-get upgrade -y \
    && rm -rf /var/lib/apt/lists/*

# Copier les dépendances
COPY requirements.txt .

# Installation des dépendances et correction setuptools
RUN pip install --no-cache-dir --upgrade pip \
    && pip install --no-cache-dir -r requirements.txt \
    && python -m pip install --no-cache-dir --upgrade "setuptools>=78.1.1" \
    && python -c "import setuptools; print(setuptools.__version__)"

# Copier le code source
COPY src/ src/

# Port de l'application
EXPOSE 5000

# Lancer l'application
CMD ["python", "src/app.py"]
