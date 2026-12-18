FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

COPY requirements.txt ./
RUN apt-get update \
    && apt-get install -y --no-install-recommends libtk8.6 fonts-dejavu-core \
    && rm -rf /var/lib/apt/lists/* \
    && pip install --no-cache-dir -r requirements.txt

COPY app/myapi.py ./myapi.py
COPY demo.py ./demo.py
COPY assets ./assets

RUN useradd --create-home appuser && chown -R appuser:appuser /app
USER appuser

EXPOSE 8000


CMD ["uvicorn", "myapi:app", "--host", "0.0.0.0", "--port", "8000"]
