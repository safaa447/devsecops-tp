
FROM python:3.13-slim

WORKDIR /app

RUN apt-get update && apt-get upgrade -y \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .

RUN pip install --no-cache-dir --upgrade pip \
    && pip install --no-cache-dir "setuptools>=78.1.1" \
    && pip install --no-cache-dir -r requirements.txt

COPY src/ src/

EXPOSE 5000

CMD ["python", "src/app.py"]
