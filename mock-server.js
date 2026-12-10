const http = require('node:http');

const portArg = process.argv.indexOf('--port');
const port = portArg >= 0 ? Number(process.argv[portArg + 1]) : 8080;
const originArg = process.argv.indexOf('--origin');
const allowedOrigin = originArg >= 0 ? process.argv[originArg + 1] : '*';

const brands = [
  ['Volt Labs', 'Россия', 2012, 8], ['North Star', 'США', 2008, 6],
  ['Ridge Fuel', 'Канада', 2015, 5], ['Pulse Works', 'Германия', 2004, 7],
];
let drinks = Array.from({ length: 24 }, (_, i) => ({
  id: i + 1,
  name: ['Pulse Original', 'Volt Citrus', 'Neon Berry', 'Rush Zero', 'Storm Tropical', 'Flash Mango'][i % 6] + ` ${Math.floor(i / 8) + 1}`,
  brand: brands[i % brands.length][0], flavor: ['цитрус', 'ягоды', 'манго', 'лайм'][i % 4],
  category: i % 3 === 0 ? 'Классический' : i % 3 === 1 ? 'Без сахара' : 'Функциональный',
  caffeine: 80 + (i % 5) * 40, volume: i % 2 === 0 ? 330 : 500,
  price: 99 + (i % 7) * 30, year: 2019 + (i % 6), sugarFree: i % 3 === 1,
  deletedAt: null,
}));
const users = new Map([
  ['reader', { id: 1, name: 'Иван Читатель', email: 'reader@volt.test', password: 'Reader123!', role: 'READER' }],
  ['librarian', { id: 2, name: 'Ольга Менеджер', email: 'manager@volt.test', password: 'Manager123!', role: 'LIBRARIAN' }],
  ['admin', { id: 3, name: 'Администратор Volt', email: 'admin@volt.test', password: 'Admin123!', role: 'ADMIN' }],
]);
function publicUser(user) { return { id: user.id, name: user.name, email: user.email, role: user.role }; }
function authUser(req) { const value = req.headers.authorization || ''; if (!value.startsWith('Bearer ')) return null; const username = value.slice(7).replace(/^token-/, ''); return users.get(username) || null; }

function send(res, status, body) {
  res.writeHead(status, { 'Access-Control-Allow-Origin': allowedOrigin, 'Access-Control-Allow-Methods': 'GET,POST,PUT,DELETE,OPTIONS', 'Access-Control-Allow-Headers': 'Content-Type,Authorization', 'Content-Type': 'application/json; charset=utf-8' });
  res.end(JSON.stringify(body));
}
function readBody(req) { return new Promise((resolve) => { let raw = ''; req.on('data', (chunk) => { raw += chunk; }); req.on('end', () => { try { resolve(raw ? JSON.parse(raw) : {}); } catch (_) { resolve({}); } }); }); }
function page(rows, url) {
  const search = (url.searchParams.get('search') || '').toLowerCase();
  const category = url.searchParams.get('category'); const brand = url.searchParams.get('brand');
  const from = Number(url.searchParams.get('yearFrom') || 0); const to = Number(url.searchParams.get('yearTo') || 9999);
  let result = rows.filter((x) => url.searchParams.get('includeDeleted') === 'true' || !x.deletedAt).filter((x) => !search || `${x.name} ${x.brand} ${x.flavor}`.toLowerCase().includes(search)).filter((x) => !category || x.category === category).filter((x) => !brand || x.brand === brand).filter((x) => x.year >= from && x.year <= to);
  const [sort = 'name', direction = 'asc'] = (url.searchParams.get('sort') || 'name,asc').split(',');
  result.sort((a, b) => { const av = a[sort] ?? a.name; const bv = b[sort] ?? b.name; const c = typeof av === 'string' ? av.localeCompare(bv) : av - bv; return direction === 'desc' ? -c : c; });
  const pageNumber = Math.max(1, Number(url.searchParams.get('page') || 1)); const size = Math.max(1, Number(url.searchParams.get('size') || 10)); const start = (pageNumber - 1) * size;
  return { items: result.slice(start, start + size), page: pageNumber, size, total: result.length };
}

const server = http.createServer(async (req, res) => {
  if (req.method === 'OPTIONS') return send(res, 204, {});
  const url = new URL(req.url, `http://${req.headers.host}`);
  if (url.pathname === '/api/__health') return send(res, 200, { status: 'ok' });
  if (url.pathname === '/api/auth/login' && req.method === 'POST') { const body = await readBody(req); const user = users.get(body.username); if (!user || user.password !== body.password) return send(res, 401, { message: 'Неверный логин или пароль' }); return send(res, 200, { accessToken: `token-${body.username}`, refreshToken: `refresh-${body.username}`, user: publicUser(user) }); }
  if (url.pathname === '/api/auth/register' && req.method === 'POST') { const body = await readBody(req); const key = 'reader'; const user = { ...users.get('reader'), name: body.name || 'Новый пользователь', email: body.email || 'reader@volt.test' }; users.set(key, user); return send(res, 201, { accessToken: `token-${key}`, refreshToken: `refresh-${key}`, user: publicUser(user) }); }
  if (url.pathname === '/api/auth/me' && req.method === 'GET') { const user = authUser(req); return user ? send(res, 200, publicUser(user)) : send(res, 401, { message: 'Требуется вход в систему' }); }
  if (url.pathname === '/api/auth/refresh' && req.method === 'POST') { const body = await readBody(req); const key = String(body.refreshToken || '').replace(/^refresh-/, ''); const user = users.get(key); return user ? send(res, 200, { accessToken: `token-${key}`, refreshToken: `refresh-${key}`, user: publicUser(user) }) : send(res, 401, { message: 'Refresh токен истёк' }); }
  if (url.pathname.startsWith('/api/') && !url.pathname.startsWith('/api/auth/') && !authUser(req)) return send(res, 401, { message: 'Требуется вход в систему' });
  if (url.searchParams.get('__fail') === '500') return send(res, 500, { message: 'Тестовая ошибка сервера' });
  const delay = Number(url.searchParams.get('__delay') || process.env.MOCK_DELAY || 0);
  if (delay) await new Promise((r) => setTimeout(r, delay));
  if (url.pathname === '/api/drinks' && req.method === 'GET') return send(res, 200, page(drinks, url));
  if (url.pathname === '/api/brands' && req.method === 'GET') return send(res, 200, { items: brands.map((x, i) => ({ id: i + 1, name: x[0], country: x[1], founded: x[2], products: x[3] })), page: 1, size: 10, total: brands.length });
  const match = url.pathname.match(/^\/api\/drinks\/(\d+)$/); const id = match ? Number(match[1]) : null;
  if (id != null && req.method === 'GET') { const item = drinks.find((x) => x.id === id); return item ? send(res, 200, item) : send(res, 404, { message: 'Напиток не найден' }); }
  if (id != null && req.method === 'DELETE') { const item = drinks.find((x) => x.id === id); if (!item) return send(res, 404, { message: 'Напиток не найден' }); if (url.searchParams.get('hard') === 'true') drinks = drinks.filter((x) => x.id !== id); else item.deletedAt = new Date().toISOString(); return send(res, 204, {}); }
  if (id != null && req.method === 'POST' && url.pathname.endsWith('/restore')) { const item = drinks.find((x) => x.id === id); if (!item) return send(res, 404, { message: 'Напиток не найден' }); item.deletedAt = null; return send(res, 200, item); }
  if (url.pathname === '/api/drinks/bulk-delete' && req.method === 'POST') { const body = await readBody(req); let count = 0; for (const x of drinks) if ((body.ids || []).includes(x.id) && !x.deletedAt) { x.deletedAt = new Date().toISOString(); count++; } return send(res, 200, { deleted: count }); }
  if (url.pathname === '/api/drinks' && req.method === 'POST') { if (authUser(req).role === 'READER') return send(res, 403, { message: 'Только менеджер может изменять каталог' }); const body = await readBody(req); if (drinks.some((x) => x.name === body.name)) return send(res, 409, { message: 'Такой напиток уже существует' }); if (Number(body.caffeine) > 300) return send(res, 422, { message: 'Проверьте данные напитка', errors: { caffeine: 'Сервер разрешает не более 300 мг кофеина' } }); const item = { ...body, id: Math.max(...drinks.map((x) => x.id)) + 1, deletedAt: null }; drinks.push(item); return send(res, 201, item); }
  if (id != null && req.method === 'PUT') { const index = drinks.findIndex((x) => x.id === id); if (index < 0) return send(res, 404, { message: 'Напиток не найден' }); drinks[index] = { ...drinks[index], ...(await readBody(req)), id }; return send(res, 200, drinks[index]); }
  send(res, 404, { message: 'Маршрут не найден' });
});
server.listen(port, () => console.log(`Mock API: http://localhost:${port}/api (CORS: ${allowedOrigin})`));
