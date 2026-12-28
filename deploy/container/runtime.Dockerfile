# Fresh local node. PostgreSQL is initialized separately. No host venv is copied.
FROM python:3.13.12-slim@sha256:f1927c75e81efd1e091dbd64b6c0ecaa5630b38635a3d1c04034ac636e1f94c8
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 OPENBLAS_NUM_THREADS=1 \
    OMP_NUM_THREADS=1 MKL_NUM_THREADS=1 HOME=/tmp
WORKDIR /app
COPY deploy/container/requirements.txt /tmp/requirements.txt
RUN python -m pip install --no-cache-dir --only-binary=:all: -r /tmp/requirements.txt \
    && python -m pip check
COPY frontier/ frontier/
COPY attention/ attention/
COPY engineering/ engineering/
COPY frontier_adapters/ frontier_adapters/
COPY connectors/ connectors/
COPY seeds/ seeds/
COPY site/ site/
COPY deploy/container/init.py /app/init.py
USER 1000:1000
RUN python -c 'import frontier.web, frontier.mcp_remote, psycopg, mcp'
CMD ["python","-m","frontier.web","--namespace","delphi-frontier","--schema","public","--site","/app/site","--port","8971","--public-read","--insecure-cookies"]
