'use strict';

const path = require('path');
const express = require('express');
const cors = require('cors');
const jwt = require('jsonwebtoken');
const { v4: uuidv4 } = require('uuid');

require('dotenv').config({ path: path.join(__dirname, '.env') });

const HMS_APP_ACCESS_KEY = process.env.HMS_APP_ACCESS_KEY;
const HMS_APP_SECRET = process.env.HMS_APP_SECRET;
const PORT = Number(process.env.PORT) || 3000;
const TOKEN_TTL_SECONDS = 24 * 60 * 60;

if (!HMS_APP_ACCESS_KEY || !HMS_APP_SECRET) {
  console.error(
    'Missing HMS_APP_ACCESS_KEY or HMS_APP_SECRET. Copy .env.example to .env and set values.',
  );
  process.exit(1);
}

const app = express();

app.use(cors());
app.use(express.json());

app.get('/health', (_req, res) => {
  res.json({ ok: true });
});

app.get('/token', (req, res) => {
  const userId = req.query.userId;
  const roomId = req.query.roomId;
  const role = req.query.role;

  if (!userId || !roomId || !role) {
    return res.status(400).json({
      error: 'Missing required query parameters: userId, roomId, role',
    });
  }

  const now = Math.floor(Date.now() / 1000);

  const payload = {
    access_key: HMS_APP_ACCESS_KEY,
    type: 'app',
    version: 2,
    room_id: String(roomId),
    user_id: String(userId),
    role: String(role),
    iat: now,
    exp: now + TOKEN_TTL_SECONDS,
    jti: uuidv4(),
  };

  try {
    const token = jwt.sign(payload, HMS_APP_SECRET, { algorithm: 'HS256' });

    return res.json({
      token,
      roomId: String(roomId),
      userId: String(userId),
    });
  } catch (err) {
    console.error('[token] sign failed', err);
    return res.status(500).json({ error: 'Failed to generate token' });
  }
});

app.use((_req, res) => {
  res.status(404).json({ error: 'Not found' });
});

const server = app.listen(PORT, () => {
  console.log(`100ms token server listening on http://localhost:${PORT}`);
  console.log('GET /token?userId=<id>&roomId=<id>&role=<role>');
});

server.on('error', (err) => {
  if (err.code === 'EADDRINUSE') {
    console.error(
      `Port ${PORT} is already in use. Stop the other process or set PORT in .env.`,
    );
    console.error('Windows: netstat -ano | findstr :3000  then  taskkill /PID <pid> /F');
    process.exit(1);
  }
  throw err;
});
