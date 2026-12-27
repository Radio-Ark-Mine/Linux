#!/usr/bin/env node
"use strict";

const http = require("node:http");
const fs = require("node:fs");
const path = require("node:path");
const { spawn } = require("node:child_process");

const HOST = process.env.AUDIO_HOST || "0.0.0.0";
const PORT = Number(process.env.AUDIO_PORT || 6090);
const SINK = process.env.AUDIO_SINK || "linux_audio";
const BITRATE = process.env.AUDIO_BITRATE || "64000";
const PAGE = path.join(__dirname, "audio.html");

if (!/^[0-9]+$/.test(process.env.AUDIO_PORT || "6090")) {
  throw new Error("AUDIO_PORT must be numeric.");
}
if (!Number.isInteger(PORT) || PORT < 1 || PORT > 65535) {
  throw new Error("AUDIO_PORT must be between 1 and 65535.");
}
if (!/^[0-9]+$/.test(BITRATE) || Number(BITRATE) < 1) {
  throw new Error("AUDIO_BITRATE must be a positive integer.");
}

function send(res, status, type, body) {
  res.writeHead(status, {
    "Content-Type": type,
    "Cache-Control": "no-store",
    "X-Content-Type-Options": "nosniff",
  });
  res.end(body);
}

const streams = new Set();

const server = http.createServer((req, res) => {
  let url;
  try {
    url = new URL(req.url || "/", `http://${req.headers.host || "localhost"}`);
  } catch {
    return send(res, 400, "text/plain; charset=utf-8", "Invalid Host header.");
  }

  if (url.pathname === "/health") {
    return send(res, 200, "application/json; charset=utf-8", JSON.stringify({
      status: "ok",
      audioSink: SINK,
      sampleRate: 48000,
      channels: 2,
      codec: "Opus",
      bitrate: BITRATE,
    }));
  }

  if (url.pathname === "/" || url.pathname === "/audio.html") {
    fs.readFile(PAGE, (err, data) => {
      if (err) return send(res, 500, "text/plain; charset=utf-8", "Audio player page is missing.");
      send(res, 200, "text/html; charset=utf-8", data);
    });
    return;
  }

  if (url.pathname !== "/stream") {
    return send(res, 404, "text/plain; charset=utf-8", "Not found");
  }

  const args = [
    "-hide_banner", "-loglevel", "warning", "-nostats",
    "-f", "pulse", "-i", `${SINK}.monitor`,
    "-vn", "-ac", "2", "-ar", "48000",
    "-c:a", "libopus", "-b:a", BITRATE,
    "-application", "audio", "-frame_duration", "20",
    "-vbr", "on",
    "-flush_packets", "1",
    "-f", "ogg", "-page_duration", "20000",
    "pipe:1",
  ];

  if (req.method !== "GET") {
    // A HEAD request must not leave an FFmpeg process running.
    res.writeHead(req.method === "HEAD" ? 200 : 405, { "Content-Type": "audio/ogg", "Allow": "GET, HEAD" });
    return res.end();
  }

  const ffmpeg = spawn("ffmpeg", args, { stdio: ["ignore", "pipe", "pipe"] });
  streams.add(ffmpeg);

  res.writeHead(200, {
    "Content-Type": "audio/ogg",
    "Cache-Control": "no-store, no-cache, must-revalidate",
    "Pragma": "no-cache",
    "Connection": "keep-alive",
    "X-Content-Type-Options": "nosniff",
  });

  // pipe() honours backpressure, so a slow client cannot grow memory without limit.
  ffmpeg.stdout.pipe(res);

  ffmpeg.stderr.on("data", (chunk) => {
    const message = chunk.toString().trim();
    if (message) process.stderr.write(`[audio/ffmpeg] ${message}\n`);
  });

  ffmpeg.on("error", (err) => {
    process.stderr.write(`[audio] Could not start FFmpeg: ${err.message}\n`);
    streams.delete(ffmpeg);
    if (!res.destroyed) res.end();
  });

  ffmpeg.on("close", (code) => {
    streams.delete(ffmpeg);
    if (code && code !== 255) {
      process.stderr.write(`[audio] FFmpeg exited with code ${code}\n`);
    }
    if (!res.destroyed) res.end();
  });

  res.on("close", () => {
    if (!ffmpeg.killed && !res.writableEnded) ffmpeg.kill("SIGTERM");
  });
});

server.listen(PORT, HOST, () => {
  console.log(`[audio] HTTP audio player listening on http://${HOST}:${PORT}`);
  console.log(`[audio] Capturing ${SINK}.monitor as 48 kHz stereo Opus at ${BITRATE}`);
});

server.on("error", (err) => {
  process.stderr.write(`[audio] HTTP server failed to start: ${err.message}\n`);
  process.exit(1);
});

function shutdown() {
  for (const ffmpeg of streams) ffmpeg.kill("SIGTERM");
  server.close(() => process.exit(0));
  setTimeout(() => process.exit(0), 1500).unref();
}
process.on("SIGTERM", shutdown);
process.on("SIGINT", shutdown);
