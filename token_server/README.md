# Agora Token Server

Minimal Express server that mints short-lived [Agora](https://www.agora.io/) RTC tokens for the Guru and Trainer Flutter apps.

## Setup

```bash
cd token_server
npm install
cp .env.example .env
```

Edit `.env` with credentials from [Agora Console](https://console.agora.io/) → your project → **Developer**:

```env
AGORA_APP_ID=your_app_id_here
AGORA_APP_CERTIFICATE=your_primary_certificate_here
PORT=3000
```

Never commit `.env` or expose `AGORA_APP_CERTIFICATE` in mobile clients.

## Run

```bash
node server.js
```

Server listens on `http://localhost:3000` (or the `PORT` in `.env`).

## API

### `GET /token`

Query parameters:

| Param | Required | Description |
|-------|----------|-------------|
| `userId` | Yes | App user id (mapped to stable Agora UID) |
| `roomId` | Yes | Agora channel name |
| `role` | Yes | `host`, `member`, or `audience` / `subscriber` |

**Response** `200`:

```json
{
  "token": "<rtc_token>",
  "roomId": "demo-room",
  "userId": "member-dk",
  "uid": 123456789,
  "appId": "<your_app_id>"
}
```

### `GET /health`

Liveness check: `{ "ok": true, "provider": "agora" }`.

## Test with curl

```bash
curl "http://localhost:3000/token?userId=test-user&roomId=demo-room&role=host"
```

## Security

- Certificate stays server-side only.
- Use HTTPS in staging and production.
