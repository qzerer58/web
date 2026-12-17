FROM python:3.12-slim
ENV PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1
WORKDIR /srv/ipc
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt && useradd -r -u 10001 ipc
COPY manage.py .
COPY portal portal
COPY registry registry
COPY web web
USER ipc
CMD ["gunicorn","--no-control-socket","--bind","0.0.0.0:8000","--workers","2","--timeout","60","portal.wsgi:application"]
