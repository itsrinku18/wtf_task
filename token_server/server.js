'use strict';

const path = require('path');
const express = require('express');
const cors = require('cors');
const { RtcTokenBuilder, RtcRole } = require('agora-access-token');

require('dotenv').config({ path: path.join(__dirname, '.env') });

const AGORA_APP_ID = process.env.AGORA_APP_ID;
const AGORA_APP_CERTIFICATE = process.env.AGORA_APP_CERTIFICATE;
const PORT = Number(process.env.PORT) || 3000;
const TOKEN_TTL_SECONDS = 24 * 60 * 60;

if (!AGORA_APP_ID || !AGORA_APP_CERTIFICATE) {
  console.error(
    'Missing AGORA_APP_ID or AGORA_APP_CERTIFICATE. Copy .env.example to .env and set values.',
  );
  process.exit(1);
}

/** Stable Agora UID from app user id (must match shared/lib/call/agora_uid.dart). */
function uidFromUserId(userId) {
  let hash = 0;
  for (let i = 0; i < userId.length; i += 1) {
    hash = (hash * 31 + userId.charCodeAt(i)) | 0;
  }
  const uid = Math.abs(hash) % 2147483647;
  return uid === 0 ? 1 : uid;
}

function rtcRoleForAppRole(role) {
  const normalized = String(role).toLowerCase();
  if (normalized === 'audience' || normalized === 'subscriber') {
    return RtcRole.SUBSCRIBER;
  }
  return RtcRole.PUBLISHER;
}

const app = express();

app.use(cors());
app.use(express.json());

app.get('/health', (_req, res) => {
  res.json({ ok: true, provider: 'agora' });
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

  const channelName = String(roomId);
  const uid = uidFromUserId(String(userId));
  const rtcRole = rtcRoleForAppRole(role);
  const now = Math.floor(Date.now() / 1000);
  const privilegeExpiredTs = now + TOKEN_TTL_SECONDS;

  try {
    const token = RtcTokenBuilder.buildTokenWithUid(
      AGORA_APP_ID,
      AGORA_APP_CERTIFICATE,
      channelName,
      uid,
      rtcRole,
      privilegeExpiredTs,
    );

    return res.json({
      token,
      roomId: channelName,
      userId: String(userId),
      uid,
      appId: AGORA_APP_ID,
    });
  } catch (err) {
    console.error('[token] build failed', err);
    return res.status(500).json({ error: 'Failed to generate token' });
  }
});

app.use((_req, res) => {
  res.status(404).json({ error: 'Not found' });
});

const server = app.listen(PORT, () => {
  console.log(`Agora token server listening on http://localhost:${PORT}`);
  console.log('GET /token?userId=<id>&roomId=<channel>&role=<role>');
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
