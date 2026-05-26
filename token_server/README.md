# 100ms Token Server

Minimal Express server that mints short-lived [100ms](https://www.100ms.live/) auth tokens for the Guru and Trainer Flutter apps.

## Setup

```bash
cd token_server
npm install
cp .env.example .env
```

Edit `.env` with your dashboard credentials:

```env
HMS_APP_ACCESS_KEY=your_key_here
HMS_APP_SECRET=your_secret_here
PORT=3000
```

## Run

```bash
node server.js
```

Or:

```bash
npm start
```

Server listens on `http://localhost:3000` (or the `PORT` in `.env`).

## API

### `GET /token`

Query parameters:

| Param | Required | Description |
|-------|----------|-------------|
| `userId` | Yes | Unique user id for this session |
| `roomId` | Yes | 100ms room id |
| `role` | Yes | Template role name (e.g. `host`, `guest`) |

**Response** `200`:

```json
{
  "token": "<jwt>",
  "roomId": "room-123",
  "userId": "user-456"
}
```

JWT payload (HS256, signed with `HMS_APP_SECRET`):

```json
{
  "access_key": "<HMS_APP_ACCESS_KEY>",
  "type": "app",
  "version": 2,
  "room_id": "<roomId>",
  "user_id": "<userId>",
  "role": "<role>",
  "iat": 1716729600,
  "exp": 1716816000,
  "jti": "<uuid>"
}
```

Token lifetime: **24 hours**.

### `GET /health`

Liveness check: `{ "ok": true }`.

## Test with curl

```bash
curl "http://localhost:3000/token?userId=test-user&roomId=test-room&role=host"
```

Example response:

```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "roomId": "test-room",
  "userId": "test-user"
}
```

## Security

- Never commit `.env` or expose `HMS_APP_SECRET` in mobile clients.
- Use HTTPS in staging and production.
- Validate `roomId` and `role` against your backend rules before signing in production.
