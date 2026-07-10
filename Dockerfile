FROM python:3.11-slim

# System deps: ffmpeg for yt-dlp post-processing (merging video+audio, etc.)
RUN apt-get update \
    && apt-get install -y --no-install-recommends ffmpeg ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Hugging Face Docker Space default port
ENV PORT=7860 \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    MEDIADOWNLOADER_MODE=server \
    YT_DLP_BIN=yt-dlp \
    FFMPEG_BIN=/usr/bin/ffmpeg

WORKDIR /app

# Install yt-dlp and small Python helpers
RUN pip install --no-cache-dir --upgrade pip \
    && pip install --no-cache-dir yt-dlp

# Copy server source
COPY server.py /app/server.py

# Hugging Face Spaces expects the app to bind 0.0.0.0:7860
EXPOSE 7860

# Lightweight healthcheck (HF Spaces will reuse this)
HEALTHCHECK --interval=30s --timeout=10s --start-period=20s --retries=3 \
    CMD python -c "import urllib.request,sys; \
sys.exit(0 if urllib.request.urlopen('http://127.0.0.1:7860/healthz', timeout=5).status == 200 else 1)"

CMD ["python", "server.py"]
