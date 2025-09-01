---
title: AI Article Summarizer (Qwen + Kokoro)
emoji: 📰
colorFrom: indigo
colorTo: purple
sdk: docker
pinned: false
license: apache-2.0
short_description: Dark, fluid Flask app that scrapes articles, summarizes with Qwen 0.6B, and optionally speaks results with Kokoro TTS. CPU-only, no accounts needed.
---

# AI Article Summarizer

Dark, fluid Flask app that scrapes articles, summarizes with **Qwen 0.6B**, and optionally speaks results with **Kokoro TTS**.  
Runs on the free CPU tier. First run downloads models; later requests are fast.

## Tips
- If a site blocks scraping, paste the text or set `ALLOW_PROXY_FALLBACK=1` in Space settings.
- Status endpoint: `/status`.
