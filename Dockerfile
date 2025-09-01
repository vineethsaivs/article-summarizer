# Small, compatible base image
FROM python:3.10-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    HF_HOME=/cache/hf \
    TRANSFORMERS_CACHE=/cache/hf \
    TORCH_HOME=/cache/torch \
    PORT=7860 \
    RUNNING_GUNICORN=1 \ 
    # Optional: set 1 to allow proxy fallback for stubborn sites (non-paywalled).
    ALLOW_PROXY_FALLBACK=0

# System deps: espeak-ng for Kokoro phonemizer, sndfile for soundfile, ffmpeg optional
RUN apt-get update && apt-get install -y --no-install-recommends \
    espeak-ng ffmpeg libsndfile1 git build-essential \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Install Python deps first to leverage Docker layer caching
COPY requirements.txt .
RUN pip install --upgrade pip && pip install -r requirements.txt

# (Optional but useful) Preload models during build so first start is snappy
# If this step times out in your Space, just comment it out.
RUN python - <<'PY'
from transformers import AutoModelForCausalLM, AutoTokenizer
print("Downloading Qwen/Qwen3-0.6B…")
AutoTokenizer.from_pretrained("Qwen/Qwen3-0.6B")
AutoModelForCausalLM.from_pretrained("Qwen/Qwen3-0.6B", torch_dtype="auto", device_map="auto")
print("Priming Kokoro…")
from kokoro import KPipeline
KPipeline(lang_code="a")
print("Preload done.")
PY

# Copy the app
COPY . .

# Flask will read PORT from env (default 7860). We already handle this in app.py.
EXPOSE 7860
CMD ["python", "app.py"]
