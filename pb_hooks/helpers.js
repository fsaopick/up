function bodyOf(e) {
  const data = new DynamicModel({ username: '', email: '', password: '', passwordConfirm: '', name: '', flavor: '', category: '', brand: '', caffeine: 0, caffeineMg: 0, volume: 0, volumeMl: 0, price: 0, year: 0, sugarFree: false, ids: [] });
  e.bindBody(data); return data;
}
function roleOf(e) { return e.auth ? e.auth.getString('role') : ''; }
function manager(e) { return roleOf(e) == 'MANAGER' || roleOf(e) == 'ADMIN'; }
function userJson(record) { return record.publicExport(); }
function authJson(record) { return { accessToken: record.newAuthToken(), refreshToken: record.id, user: userJson(record) }; }
function findByLegacy(collection, value) {
  const numeric = Number(value);
  if (!Number.isNaN(numeric)) { try { return $app.findFirstRecordByFilter(collection, 'legacyId = {:id}', { id: numeric }); } catch (_) {} }
  try { return $app.findFirstRecordByData(collection, 'name', String(value)); } catch (_) { return null; }
}
function numberValue(value, fallback) { const n = Number(value); return Number.isFinite(n) ? n : fallback; }
function drinkJson(record) {
  const brand = record.getString('brand'); const category = record.getString('category'); let b = null; let c = null;
  try { b = $app.findRecordById('brands', brand); } catch (_) {} try { c = $app.findRecordById('categories', category); } catch (_) {}
  return { id: record.getInt('legacyId'), remoteId: record.id, name: record.getString('name'), brand: b ? b.getString('name') : brand, flavor: record.getString('flavor'), category: c ? c.getString('name') : category, caffeine: record.getInt('caffeineMg'), volume: record.getInt('volumeMl'), price: record.getFloat('price'), year: record.getInt('year'), sugarFree: record.getBool('sugarFree'), deletedAt: record.getString('deletedAt') || null };
}
function brandJson(record) {
  let products = 0;
  try { products = $app.findRecordsByFilter('drinks', 'brand = "' + record.id + '"', '', 500, 0).length; } catch (_) {}
  return { id: record.getInt('legacyId'), remoteId: record.id, name: record.getString('name'), country: record.getString('country'), founded: 2000, products, deletedAt: null };
}
function requireManager(e) { if (!manager(e)) throw new ForbiddenError('Только менеджер может изменять каталог'); }
module.exports = { bodyOf, roleOf, manager, userJson, authJson, findByLegacy, numberValue, drinkJson, brandJson, requireManager };
