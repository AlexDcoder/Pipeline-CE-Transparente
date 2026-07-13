# Dockerfile
FROM python:3.12-slim

# Instala dependências de sistema (gcc, libpq-dev para psycopg2, e fontconfig para WeasyPrint)
RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    libpq-dev \
    fontconfig \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Instala o uv
RUN pip install --no-cache-dir uv

# Copia arquivos de dependências para cache
COPY pyproject.toml uv.lock* ./

# Instala as dependências globalmente (sem venv) usando uv
RUN if [ -f uv.lock ]; then \
        uv sync --no-dev --frozen --system; \
    else \
        uv pip install --system .; \
    fi

# Copia todo o código (incluindo dags, services, etc.)
COPY . .

# Define variáveis de ambiente do Airflow
ENV AIRFLOW_HOME=/app/airflow
ENV AIRFLOW__CORE__EXECUTOR=LocalExecutor
ENV AIRFLOW__DATABASE__SQL_ALCHEMY_CONN=postgresql+psycopg2://airflow:airflow@postgres/airflow
ENV PYTHONPATH=/app

# Expõe a porta do webserver
EXPOSE 8080

# O comando será sobrescrito no docker-compose
CMD ["airflow", "webserver"]