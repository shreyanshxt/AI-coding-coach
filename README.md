# AI Coding Coach (prototype)

Early prototype of an AI coding coach. You solve problems in a browser code editor and get AI feedback on your code in real time.

- **Frontend:** Next.js, TypeScript, Tailwind CSS, Monaco editor, Recharts, WebSocket updates. See [readme_frontend.md](readme_frontend.md).
- **Backend:** Python service in [backend_structure.py](backend_structure.py) that calls the OpenAI API.

## Status

This repository holds the source files from the first prototype as flat files, not yet a runnable project layout. [integration_guide.md](integration_guide.md) describes how the pieces fit together.

## Configuration

Set `OPENAI_API_KEY` in your environment. Never commit a real key.
