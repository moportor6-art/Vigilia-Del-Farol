'use strict';
// Servidor de salas de Vigilia del Farol: junta a dos personas por un código de cinco letras y pasa sus mensajes. No guarda nada.
const http = require('node:http');
const crypto = require('node:crypto');
const { WebSocketServer, WebSocket } = require('ws');
const LETRAS = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const MAX_SALAS = 500;
const salas = new Map();
const di = (s, o) => { if (s?.readyState === WebSocket.OPEN) s.send(JSON.stringify(o)); };
const nuevo = () => {
  let c;
  do { c = Array.from(crypto.randomBytes(5), b => LETRAS[b % LETRAS.length]).join(''); } while (salas.has(c));
  return c;
};
const web = http.createServer((q, r) => { r.writeHead(q.url === '/health' || q.url === '/' ? 200 : 404, { 'Content-Type': 'text/plain; charset=utf-8' }).end('Vigilia del Farol, salas: ' + salas.size); });
const srv = new WebSocketServer({ server: web, maxPayload: 1 << 20, perMessageDeflate: false });
srv.on('connection', s => {
  s.vivo = true; s.sala = null; s.fallos = 0; s.cuenta = 0;
  s.on('pong', () => { s.vivo = true; });
  s.on('error', () => {});
  s.on('message', (d, binario) => {
    if (++s.cuenta > 400) { s.close(1008, 'Demasiados mensajes'); return; }
    const sala = s.sala;
    if (binario) {
      const otra = sala && (sala.una === s ? sala.dos : sala.una);
      if (otra?.readyState === WebSocket.OPEN && otra.bufferedAmount < 4_000_000) otra.send(d, { binary: true });
      return;
    }
    let q; try { q = JSON.parse(d.toString()); } catch { return; }
    if (!q || typeof q !== 'object' || sala) return;
    if (q.crea) {
      if (salas.size >= MAX_SALAS) { di(s, { error: 'El servidor está lleno' }); return; }
      const c = nuevo(); s.sala = { c, una: s, dos: null }; salas.set(c, s.sala); di(s, { sala: c });
    } else if (typeof q.entra === 'string') {
      const t = salas.get(q.entra.toUpperCase());
      if (!t || t.dos) { di(s, { error: t ? 'Esa sala ya está completa' : 'No hay ninguna sala con ese código' }); if (++s.fallos >= 5) s.close(1008, 'Demasiados intentos'); return; }
      t.dos = s; s.sala = t; di(t.una, { listo: 1 }); di(s, { listo: 1 });
    }
  });
  s.on('close', () => {
    const t = s.sala; if (!t) return;
    salas.delete(t.c);
    const otra = t.una === s ? t.dos : t.una;
    di(otra, { fuera: 1 }); if (otra) otra.sala = null;
  });
});
setInterval(() => { for (const s of srv.clients) { s.cuenta = 0; } }, 2000).unref();
setInterval(() => { for (const s of srv.clients) { if (!s.vivo) { s.terminate(); continue; } s.vivo = false; s.ping(); } }, 25000).unref();
const puerto = Number(process.env.PORT) || 8080;
web.listen(puerto, '0.0.0.0', () => console.log('Salas en el puerto ' + puerto));
