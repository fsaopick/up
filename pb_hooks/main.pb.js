routerAdd('POST', '/api/auth/login', (e) => {
  const h = require(`${__hooks}/helpers.js`); const data = h.bodyOf(e);
  let record = null;
  try { record = $app.findFirstRecordByData('app_users', 'username', data.username); } catch (_) {}
  if (!record) { try { record = $app.findAuthRecordByEmail('app_users', data.username); } catch (_) {} }
  if (!record || !record.validatePassword(data.password)) return e.json(401, { message: 'Неверный логин или пароль' });
  return e.json(200, h.authJson(record));
});

routerAdd('POST', '/api/auth/register', (e) => {
  const h = require(`${__hooks}/helpers.js`); const data = h.bodyOf(e);
  const collection = $app.findCollectionByNameOrId('app_users');
  const record = new Record(collection);
  record.set('username', data.email.split('@')[0]);
  record.set('email', data.email); record.set('emailVisibility', true);
  record.set('name', data.name); record.set('role', 'CUSTOMER');
  record.set('password', data.password); record.set('passwordConfirm', data.password);
  try { $app.save(record); } catch (_) { return e.json(422, { message: 'Проверьте данные регистрации', errors: { email: 'Email уже используется' } }); }
  return e.json(201, h.authJson(record));
});

routerAdd('GET', '/api/auth/me', (e) => { const h = require(`${__hooks}/helpers.js`); return e.auth ? e.json(200, h.userJson(e.auth)) : e.json(401, { message: 'Требуется вход в систему' }); }, $apis.requireAuth());
routerAdd('POST', '/api/auth/refresh', (e) => {
  const h = require(`${__hooks}/helpers.js`); const data = h.bodyOf(e); let record = null;
  try { record = $app.findRecordById('app_users', data.refreshToken); } catch (_) {}
  return record ? e.json(200, h.authJson(record)) : e.json(401, { message: 'Refresh токен истёк' });
});

routerAdd('GET', '/api/drinks', (e) => {
  const h = require(`${__hooks}/helpers.js`);
  const q = e.request.url.query(); const search = (q.get('search') || '').toLowerCase();
  const category = q.get('category') || ''; const brand = q.get('brand') || '';
  const includeDeleted = q.get('includeDeleted') == 'true';
  let rows = $app.findRecordsByFilter('drinks', 'legacyId >= 0', 'legacyId', 500, 0);
  rows = rows.filter((r) => includeDeleted || !r.getString('deletedAt'));
  rows = rows.filter((r) => { const x = h.drinkJson(r); return !search || (x.name + ' ' + x.brand + ' ' + x.flavor).toLowerCase().includes(search); });
  rows = rows.filter((r) => !category || h.drinkJson(r).category == category);
  rows = rows.filter((r) => !brand || h.drinkJson(r).brand == brand);
  const sort = q.get('sort') || 'name,asc'; const parts = sort.split(',');
  rows.sort((a, b) => { const av = h.drinkJson(a)[parts[0]]; const bv = h.drinkJson(b)[parts[0]]; const c = String(av).localeCompare(String(bv), 'ru', { numeric: true }); return parts[1] == 'desc' ? -c : c; });
  const page = Math.max(1, h.numberValue(q.get('page'), 1)); const size = Math.max(1, h.numberValue(q.get('size'), 10)); const start = (page - 1) * size;
  return e.json(200, { items: rows.slice(start, start + size).map(h.drinkJson), page, size, total: rows.length });
}, $apis.requireAuth());

routerAdd('GET', '/api/brands', (e) => {
  const rows = $app.findRecordsByFilter('brands', 'legacyId >= 0', 'legacyId', 100, 0);
  const items = rows.map((r) => ({ id: r.getInt('legacyId'), remoteId: r.id, name: r.getString('name'), country: r.getString('country'), founded: 2000, products: 0, deletedAt: null }));
  return e.json(200, { items, page: 1, size: rows.length, total: rows.length });
}, $apis.requireAuth());

routerAdd('GET', '/api/drinks/{id}', (e) => {
  const h = require(`${__hooks}/helpers.js`); let r = null; try { r = $app.findFirstRecordByFilter('drinks', 'legacyId = {:id}', { id: h.numberValue(e.request.pathValue('id'), 0) }); } catch (_) {}
  return r ? e.json(200, h.drinkJson(r)) : e.json(404, { message: 'Напиток не найден' });
}, $apis.requireAuth());

routerAdd('POST', '/api/drinks', (e) => {
  const h = require(`${__hooks}/helpers.js`); h.requireManager(e); const data = h.bodyOf(e);
  const duplicate = $app.findRecordsByFilter('drinks', 'name = {:name}', '', 1, 0, { name: data.name });
  if (duplicate.length) return e.json(409, { message: 'Такой напиток уже существует' });
  if (h.numberValue(data.caffeine, data.caffeineMg) > 300) return e.json(422, { message: 'Проверьте данные напитка', errors: { caffeine: 'Не более 300 мг кофеина' } });
  const collection = $app.findCollectionByNameOrId('drinks'); const r = new Record(collection);
  r.set('legacyId', $app.countRecords('drinks') + 1); r.set('name', data.name); r.set('flavor', data.flavor);
  r.set('caffeineMg', h.numberValue(data.caffeine, data.caffeineMg)); r.set('volumeMl', h.numberValue(data.volume, data.volumeMl));
  r.set('price', h.numberValue(data.price, 0)); r.set('year', h.numberValue(data.year, 2025)); r.set('sugarFree', data.sugarFree);
  const b = h.findByLegacy('brands', data.brand); const c = h.findByLegacy('categories', data.category);
  if (b) r.set('brand', b.id); if (c) r.set('category', c.id); $app.save(r);
  return e.json(201, h.drinkJson(r));
}, $apis.requireAuth());

routerAdd('PUT', '/api/drinks/{id}', (e) => {
  const h = require(`${__hooks}/helpers.js`); h.requireManager(e); const data = h.bodyOf(e); let r = null;
  try { r = $app.findFirstRecordByFilter('drinks', 'legacyId = {:id}', { id: h.numberValue(e.request.pathValue('id'), 0) }); } catch (_) {}
  if (!r) return e.json(404, { message: 'Напиток не найден' });
  ['name', 'flavor'].forEach((x) => { if (data[x]) r.set(x, data[x]); });
  if (data.caffeine != null || data.caffeineMg != null) r.set('caffeineMg', h.numberValue(data.caffeine, data.caffeineMg));
  if (data.volume != null || data.volumeMl != null) r.set('volumeMl', h.numberValue(data.volume, data.volumeMl));
  if (data.price != null) r.set('price', h.numberValue(data.price, 0)); if (data.year != null) r.set('year', h.numberValue(data.year, 2025));
  if (data.sugarFree != null) r.set('sugarFree', data.sugarFree); const b = h.findByLegacy('brands', data.brand); const c = h.findByLegacy('categories', data.category);
  if (b) r.set('brand', b.id); if (c) r.set('category', c.id); $app.save(r); return e.json(200, h.drinkJson(r));
}, $apis.requireAuth());

routerAdd('DELETE', '/api/drinks/{id}', (e) => {
  const h = require(`${__hooks}/helpers.js`); h.requireManager(e); let r = null; try { r = $app.findFirstRecordByFilter('drinks', 'legacyId = {:id}', { id: h.numberValue(e.request.pathValue('id'), 0) }); } catch (_) {}
  if (!r) return e.json(404, { message: 'Напиток не найден' });
  if (e.request.url.query().get('hard') == 'true') $app.delete(r); else { r.set('deletedAt', new Date().toISOString()); $app.save(r); }
  return e.json(204, {});
}, $apis.requireAuth());

routerAdd('POST', '/api/drinks/{id}/restore', (e) => {
  const h = require(`${__hooks}/helpers.js`); h.requireManager(e); let r = null; try { r = $app.findFirstRecordByFilter('drinks', 'legacyId = {:id}', { id: h.numberValue(e.request.pathValue('id'), 0) }); } catch (_) {}
  if (!r) return e.json(404, { message: 'Напиток не найден' }); r.set('deletedAt', ''); $app.save(r); return e.json(200, h.drinkJson(r));
}, $apis.requireAuth());

routerAdd('POST', '/api/drinks/bulk-delete', (e) => {
  const h = require(`${__hooks}/helpers.js`); h.requireManager(e); const data = h.bodyOf(e); let count = 0;
  (data.ids || []).forEach((id) => { try { const r = $app.findFirstRecordByFilter('drinks', 'legacyId = {:id}', { id: Number(id) }); r.set('deletedAt', new Date().toISOString()); $app.save(r); count++; } catch (_) {} });
  return e.json(200, { deleted: count });
}, $apis.requireAuth());
