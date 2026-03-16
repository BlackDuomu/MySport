# MySport Upload Server (MVP)

A temporary LAN HTTP receiver for watch uploads.

## Endpoints

- `GET /health` - health check
- `POST /upload` - accepts JSON payload and stores it as `<sessionId>.json`

## Run

```bash
cd tools/upload-server
npm start
```

By default it listens on `0.0.0.0:3000` and writes files to `tools/upload-server/uploads`.

## Environment Variables

- `PORT` (default: `3000`)
- `HOST` (default: `0.0.0.0`)
- `OUTPUT_DIR` (default: `./uploads`)

