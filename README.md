cat > README.md << 'EOF'
---
title: Article Summarizer
emoji: 📰
colorFrom: purple
colorTo: indigo
sdk: docker
license: apache-2.0
short_description: Scrape, summarize with Qwen, speak with Kokoro.
---

# Article Summarizer

Dark, fluid Flask app that scrapes articles, summarizes with **Qwen 0.6B**, and can speak results with **Kokoro TTS** (CPU-only).
EOF

git add README.md
git commit -m "Fix: add minimal valid repo card"
git push
