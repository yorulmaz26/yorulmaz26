FROM python:3.12-slim
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 FA_DATA_DIR=/data
RUN apt-get update && apt-get install -y --no-install-recommends libgomp1 tzdata && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY futbol_analiz ./futbol_analiz
VOLUME ["/data"]
EXPOSE 8000
CMD ["uvicorn", "futbol_analiz.api.app:app", "--host", "0.0.0.0", "--port", "8000"]
