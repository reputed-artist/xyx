import express from 'express';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { AccessToken } from 'livekit-server-sdk';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const PORT = Number(process.env.PORT || 3000);
const isProduction = process.env.NODE_ENV === 'production';

function sanitizeIdentifier(value: unknown, fallback: string, maxLen = 64): string {
  if (typeof value !== 'string') return fallback;
  const cleaned = value.trim().replace(/[^a-zA-Z0-9_-]/g, '-').slice(0, maxLen);
  return cleaned.length > 0 ? cleaned : fallback;
}

function sanitizeDisplayName(value: unknown, fallback: string): string {
  if (typeof value !== 'string') return fallback;
  const cleaned = value.trim().replace(/[\r\n<>]/g, '').slice(0, 64);
  return cleaned.length > 0 ? cleaned : fallback;
}

async function startServer() {
  const app = express();
  app.use(express.json({ limit: '64kb' }));

  app.get('/api/livekit/status', (_req, res) => {
    const configured = Boolean(
      process.env.LIVEKIT_URL?.trim() &&
        process.env.LIVEKIT_API_KEY?.trim() &&
        process.env.LIVEKIT_API_SECRET?.trim()
    );
    res.json({ configured });
  });

  app.post('/api/livekit/token', async (req, res) => {
    try {
      const livekitUrl = process.env.LIVEKIT_URL?.trim();
      const apiKey = process.env.LIVEKIT_API_KEY?.trim();
      const apiSecret = process.env.LIVEKIT_API_SECRET?.trim();

      if (!livekitUrl || !apiKey || !apiSecret) {
        return res.status(200).json({
          configured: false,
          reason: 'LIVEKIT_NOT_CONFIGURED',
          message:
            'LiveKit server credentials (LIVEKIT_URL, LIVEKIT_API_KEY, LIVEKIT_API_SECRET) are not configured on the server.',
        });
      }

      const roomName = sanitizeIdentifier(
        req.body?.roomName,
        'couplemadness-chat-room',
        64
      );
      const participantIdentity = sanitizeIdentifier(
        req.body?.participantIdentity,
        `partner-${Date.now()}`,
        64
      );
      const participantName = sanitizeDisplayName(
        req.body?.participantName,
        'Partner'
      );

      const token = new AccessToken(apiKey, apiSecret, {
        identity: participantIdentity,
        name: participantName,
        ttl: '30m',
      });

      token.addGrant({
        roomJoin: true,
        room: roomName,
        canPublish: true,
        canSubscribe: true,
        canPublishData: true,
      });

      const jwt = await token.toJwt();
      return res.json({
        configured: true,
        token: jwt,
        wsUrl: livekitUrl,
        roomName,
      });
    } catch (error) {
      console.error('LiveKit token generation failed:', error);
      return res.status(500).json({
        configured: false,
        error: 'Failed to generate LiveKit access token.',
      });
    }
  });

  if (!isProduction) {
    const { createServer: createViteServer } = await import('vite');
    const vite = await createViteServer({
      server: { middlewareMode: true },
      appType: 'spa',
    });
    app.use(vite.middlewares);
  } else {
    const distDir = path.resolve(__dirname, 'dist');
    app.use(express.static(distDir));
    app.get('*', (_req, res) => {
      res.sendFile(path.join(distDir, 'index.html'));
    });
  }

  app.listen(PORT, '0.0.0.0', () => {
    console.log(`Server listening on http://0.0.0.0:${PORT}`);
  });
}

startServer();
