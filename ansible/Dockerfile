FROM python:3.11-slim

RUN apt-get update && apt-get install -y \
    gcc \
    python3-dev \
    libffi-dev \
    libssl-dev \
    default-libmysqlclient-dev \
    default-mysql-client \
    pkg-config \
    iputils-ping \
    && rm -rf /var/lib/apt/lists/*

RUN pip install --no-cache-dir \
    ansible \
    pymysql \
    cryptography

WORKDIR /ansible

CMD ["tail", "-f", "/dev/null"]