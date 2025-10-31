# AI Article Summarizer (Qwen3-0.6B + Kokoro TTS)

Summarize an article from a **URL** or **pasted text** using **Qwen3-0.6B**, and optionally generate high-quality audio with **Kokoro** (neural TTS).
Built with **Flask**, **Transformers**, **trafilatura**, and **Kokoro TTS**.

> * Two input modes: **URL** or **Paste Text**
> * Clean, dark UI with **Text-to-Speech** toggle & multiple voices
> * Removes any leaked `<think>…</think>` tags automatically
> * Works locally (CPU/GPU), in **Docker**, and on **Hugging Face Spaces (Docker runtime)**

---

## Quick Start (Local)

### 1) Clone and enter the repo

```bash
git clone https://github.com/vineethsaivs/article-summarizer.git
cd article-summarizer
```

### 2) Create & activate a Python env (Python 3.10+ recommended)

```bash
python -m venv venv
source venv/bin/activate   # Windows: venv\Scripts\activate
python -m pip install -U pip
```

### 3) Install dependencies

```bash
pip install -r requirements.txt
```

> If you see a spaCy model error like
> `OSError: [E050] Can't find model 'en_core_web_sm'`, install it via:

```bash
python -m spacy download en_core_web_sm
```

### 4) (Optional) GPU

If you have CUDA and want GPU inference, install the matching PyTorch build from [https://pytorch.org/get-started/locally/](https://pytorch.org/get-started/locally/) before step 3.

### 5) Run the app

```bash
python app.py --port 5001
```

Open: **[http://localhost:5001](http://localhost:5001)**

---

## Usage

* Toggle between **URL** and **Paste Text** at the top of the form.
* Optionally enable **Text-to-Speech**, pick a voice, and click **Summarize**.
* Copy the summary or download generated audio.

### REST API (for programmatic use)

**`POST /process`**

* JSON body:

  ```json
  {
    "url": "https://example.com/article",
    "text": "…(optional: paste article text here)…",
    "generate_audio": true,
    "voice": "af_heart"
  }
  ```

  * Provide **either** `url` **or** `text` (or both—`text` will be used directly and avoids scraping issues).
* Response:

  ```json
  {
    "success": true,
    "summary": "…",
    "article_length": 12454,
    "summary_length": 334,
    "compression_ratio": 2.7,
    "timestamp": "2025-09-01 13:32:35",
    "audio_file": "/static/audio/summary_1234567890.wav",   
    "audio_duration": 20.77                                 
  }
  ```

**`GET /status`** → `{"loaded": true, "error": null}`
**`GET /voices`** → list of TTS voices (`id`, `name`, `grade`, `description`)

---

## Environment Variables

| Name                   | Default     | Description                                                             |
| ---------------------- | ----------- | ----------------------------------------------------------------------- |
| `SECRET_KEY`           | `change-me` | Flask secret key                                                        |
| `PORT`                 | `5001`      | Port for local run                                                      |
| `ALLOW_PROXY_FALLBACK` | `0`         | If `1`, scraping can use `r.jina.ai` fallback for sites that return 403 |
| `RUNNING_GUNICORN`     | `0`         | For containerized runs (the app already handles this)                   |

Set as needed:

```bash
export ALLOW_PROXY_FALLBACK=1
python app.py
```

---

## Run with Docker (Locally)

Build and run:

```bash
docker build -t article-summarizer .
docker run --rm -p 7860:7860 article-summarizer
```

Open: **[http://localhost:7860](http://localhost:7860)**

> The **Dockerfile** is set to listen on port **7860** (required by HF Spaces Docker runtime).

---

## Deploy to Hugging Face Spaces (Docker)

1. Create a new Space (Docker runtime) named e.g. `vineethsaivs/article-summarizer`.
2. Make sure your local repo has the **Dockerfile**, **requirements.txt**, and app files.
3. Authenticate and push:

```bash
python -m pip install -U "huggingface_hub[cli]"
hf auth login  # paste your HF token (Settings → Access Tokens)

git init
git add -A
git commit -m "Deploy to HF Spaces (Docker)"
git branch -M main
git remote add origin https://huggingface.co/spaces/vineethsaivs/article-summarizer.git
git push -u origin main
```

4. Watch **Logs** in the Space to confirm it builds and runs.
5. (Optional) In Space **Settings → Variables & secrets**, add:

   * `ALLOW_PROXY_FALLBACK=1` (helps with paywalled/blocked sites by using a proxy fallback)
6. If the Space shows a **static folder permission** error, the repo already includes a fix that creates `static/` at build time with write permissions.

---

## Project Structure

```
article-summarizer/
├─ app.py                     # Flask app (API + UI routes)
├─ templates/
│  └─ index.html              # Front-end (URL/Text modes, TTS UI)
├─ static/
│  ├─ audio/                  # Generated wav files (created at runtime)
│  └─ summaries/              # (reserved) summary text files
├─ requirements.txt           # Python deps
├─ Dockerfile                 # Docker build for local & HF Spaces
├─ start.sh                   # Entrypoint used by Dockerfile
├─ README.md                  # This file
└─ (other dev/test helpers)
```

---

## Key Implementation Notes

* **Scraping**: Uses `trafilatura`. If a site blocks bots (HTTP 403), set `ALLOW_PROXY_FALLBACK=1` or use **Paste Text** mode.
* **Model loading**: Qwen and Kokoro are loaded once, shared across requests.
* **Token budget**: Article text is trimmed to fit Qwen context safely.
* **Think tag stripping**: Any leaked `<think>…</think>` is removed from the final summary.
* **TTS**: Audio is written to `static/audio/*.wav` (24 kHz).
* **Security**: This is a demo app—don’t expose it as-is on the public internet without hardening.

---

## Troubleshooting

* **403 when scraping / empty summary**: Many publishers block bots. Use **Paste Text** mode or set `ALLOW_PROXY_FALLBACK=1`.
* **`en_core_web_sm` not found**: Run `python -m spacy download en_core_web_sm`.
* **PermissionError: `static`** on HF Spaces: fixed by Docker layer creating writable `static/`.
* **Slow first request**: Models load lazily on startup—watch `/status` badge until it says “Models ready”.
