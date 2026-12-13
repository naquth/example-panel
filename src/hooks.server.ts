import type { Handle } from '@sveltejs/kit';
// Di Cloudflare: teruskan /api/* (termasuk WebSocket) ke backend Rust, jadi browser tetap satu origin.
export const handle: Handle = async ({ event, resolve }) => {
  const api = (event.platform as { env?: { API_ORIGIN?: string } } | undefined)?.env?.API_ORIGIN;
  if (api && event.url.pathname.startsWith('/api/')) return fetch(new Request(api + event.url.pathname + event.url.search, event.request));
  return resolve(event);
};
