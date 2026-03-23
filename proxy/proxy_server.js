/**
 * Anthropic API CORS 代理
 * 用途：Flutter Web 无法直接请求 Anthropic API（浏览器 CORS 限制），
 *       需通过此代理服务器中转请求。
 *
 * 部署方式：
 *   npm install express http-proxy-middleware cors
 *   node proxy_server.js
 *
 * 或部署到 Vercel / Railway / Fly.io 等平台。
 *
 * 部署完成后，将地址填入：
 *   lib/features/chat/data/services/claude_api_service.dart
 *   static const String _webProxyBase = 'https://your-proxy.example.com';
 */

const express = require('express');
const { createProxyMiddleware } = require('http-proxy-middleware');
const cors = require('cors');

const app = express();
const PORT = process.env.PORT || 3000;

// 允许所有来源（生产环境请改为你的域名）
app.use(cors({
  origin: process.env.ALLOWED_ORIGIN || '*',
  methods: ['GET', 'POST', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'x-api-key', 'anthropic-version', 'anthropic-beta'],
}));

// 转发到 Anthropic API
app.use('/v1', createProxyMiddleware({
  target: 'https://api.anthropic.com',
  changeOrigin: true,
  pathRewrite: { '^/v1': '/v1' },
  on: {
    proxyReq: (proxyReq, req) => {
      // 日志（生产环境可关闭）
      console.log(`[Proxy] ${req.method} ${req.url}`);
    },
    error: (err, req, res) => {
      console.error('[Proxy Error]', err.message);
      res.status(502).json({ error: 'Proxy error', message: err.message });
    },
  },
}));

app.get('/health', (_, res) => res.json({ status: 'ok' }));

app.listen(PORT, () => {
  console.log(`CORS Proxy running on http://localhost:${PORT}`);
  console.log('Forwarding /v1/* → https://api.anthropic.com/v1/*');
});
