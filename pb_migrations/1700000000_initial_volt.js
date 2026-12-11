migrate((app) => {
  const rule = '@request.auth.id != ""';
  const managerRule = '@request.auth.role = "MANAGER" || @request.auth.role = "ADMIN"';
  const adminRule = '@request.auth.role = "ADMIN"';

  const make = (name, fields, rules = {}) => {
    const collection = new Collection({
      type: 'base',
      name,
      fields,
      listRule: rules.list ?? rule,
      viewRule: rules.view ?? rule,
      createRule: rules.create ?? managerRule,
      updateRule: rules.update ?? managerRule,
      deleteRule: rules.delete ?? adminRule,
    });
    app.save(collection);
    return collection;
  };

  const users = new Collection({
    type: 'auth',
    name: 'app_users',
    fields: [
      { type: 'text', name: 'name', required: true, min: 2, max: 80 },
      { type: 'text', name: 'username', required: true, min: 3, max: 40 },
      { type: 'select', name: 'role', values: ['CUSTOMER', 'MANAGER', 'ADMIN'], maxSelect: 1, default: 'CUSTOMER' },
      { type: 'text', name: 'phone', max: 30 },
    ],
    listRule: 'id = @request.auth.id || @request.auth.role = "ADMIN"',
    viewRule: 'id = @request.auth.id || @request.auth.role = "ADMIN"',
    createRule: '',
    updateRule: 'id = @request.auth.id || @request.auth.role = "ADMIN"',
    deleteRule: adminRule,
    passwordAuth: { enabled: true, identityFields: ['email'] },
  });
  app.save(users);

  const brands = make('brands', [
    { type: 'number', name: 'legacyId', required: true, min: 1 },
    { type: 'text', name: 'name', required: true, min: 2, max: 80 },
    { type: 'text', name: 'country', required: true, max: 60 },
    { type: 'url', name: 'website' },
  ]);
  const categories = make('categories', [
    { type: 'text', name: 'name', required: true, min: 2, max: 60 },
    { type: 'text', name: 'description', max: 300 },
  ]);
  const ingredients = make('ingredients', [
    { type: 'text', name: 'name', required: true, max: 80 },
    { type: 'text', name: 'effect', required: true, max: 160 },
    { type: 'number', name: 'caffeineMg', min: 0, max: 1000 },
  ]);
  const tags = make('tags', [
    { type: 'text', name: 'name', required: true, max: 40 },
    { type: 'text', name: 'color', max: 20 },
  ]);
  const drinks = make('drinks', [
    { type: 'number', name: 'legacyId', required: true, min: 1 },
    { type: 'text', name: 'name', required: true, min: 2, max: 120 },
    { type: 'text', name: 'flavor', required: true, max: 60 },
    { type: 'number', name: 'caffeineMg', required: true, min: 0, max: 500 },
    { type: 'number', name: 'volumeMl', required: true, min: 100, max: 2000 },
    { type: 'number', name: 'price', required: true, min: 1, max: 100000 },
    { type: 'number', name: 'year', min: 1900, max: 2100 },
    { type: 'bool', name: 'sugarFree' },
    { type: 'date', name: 'deletedAt' },
  ]);
  const warehouses = make('warehouses', [
    { type: 'text', name: 'name', required: true, max: 80 },
    { type: 'text', name: 'address', required: true, max: 160 },
  ]);
  const stock = make('stock', [
    { type: 'number', name: 'quantity', required: true, min: 0, max: 1000000 },
    { type: 'number', name: 'reserved', min: 0, max: 1000000 },
  ]);
  const cards = make('loyalty_cards', [
    { type: 'text', name: 'number', required: true, min: 8, max: 30 },
    { type: 'number', name: 'points', min: 0, max: 1000000 },
  ], { create: 'id = ""' });
  const orders = make('orders', [
    { type: 'select', name: 'status', values: ['NEW', 'PAID', 'ASSEMBLED', 'DELIVERED', 'CANCELLED'], maxSelect: 1 },
    { type: 'number', name: 'total', required: true, min: 0, max: 10000000 },
    { type: 'text', name: 'address', required: true, min: 8, max: 200 },
  ]);
  const orderItems = make('order_items', [
    { type: 'number', name: 'quantity', required: true, min: 1, max: 10000 },
    { type: 'number', name: 'unitPrice', required: true, min: 0, max: 100000 },
  ]);
  const reviews = make('reviews', [
    { type: 'number', name: 'rating', required: true, min: 1, max: 5 },
    { type: 'text', name: 'text', required: true, min: 5, max: 1000 },
    { type: 'bool', name: 'approved' },
  ]);
  const promotions = make('promotions', [
    { type: 'text', name: 'name', required: true, max: 100 },
    { type: 'number', name: 'discountPercent', required: true, min: 1, max: 90 },
    { type: 'date', name: 'startsAt', required: true },
    { type: 'date', name: 'endsAt', required: true },
  ]);

  const relation = (collection, name, target, maxSelect = 1, required = true) => {
    collection.fields.add(new RelationField({
      name,
      collectionId: target.id,
      maxSelect,
      required,
      cascadeDelete: false,
    }));
    app.save(collection);
  };

  relation(drinks, 'brand', brands);
  relation(drinks, 'category', categories);
  relation(drinks, 'ingredients', ingredients, 20, false);
  relation(drinks, 'tags', tags, 10, false);
  relation(stock, 'drink', drinks);
  relation(stock, 'warehouse', warehouses);
  relation(cards, 'user', users);
  relation(orders, 'user', users);
  relation(orderItems, 'order', orders);
  relation(orderItems, 'drink', drinks);
  relation(reviews, 'user', users);
  relation(reviews, 'drink', drinks);
  relation(promotions, 'drinks', drinks, 30, false);

  cards.updateRule = 'user = @request.auth.id || @request.auth.role = "ADMIN"';
  orders.listRule = 'user = @request.auth.id || @request.auth.role = "MANAGER" || @request.auth.role = "ADMIN"';
  orders.viewRule = orders.listRule;
  orders.createRule = 'user = @request.auth.id';
  orders.updateRule = orders.listRule;
  reviews.createRule = 'user = @request.auth.id';
  reviews.updateRule = 'user = @request.auth.id || @request.auth.role = "MANAGER" || @request.auth.role = "ADMIN"';
  app.save(cards);
  app.save(orders);
  app.save(reviews);

  const add = (collection, data) => {
    const record = new Record(collection, data);
    app.save(record);
    return record;
  };
  const volt = add(brands, { legacyId: 1, name: 'Volt Labs', country: 'Россия', website: 'https://volt.example' });
  const pulse = add(brands, { legacyId: 2, name: 'Pulse Works', country: 'Германия', website: 'https://pulse.example' });
  const classic = add(categories, { name: 'Классический', description: 'Классические энергетические напитки' });
  const zero = add(categories, { name: 'Без сахара', description: 'Напитки без добавленного сахара' });
  const focus = add(categories, { name: 'Функциональный', description: 'Напитки для концентрации и спорта' });
  const taurine = add(ingredients, { name: 'Таурин', effect: 'Поддержка энергетического обмена', caffeineMg: 0 });
  const caffeine = add(ingredients, { name: 'Кофеин', effect: 'Бодрящий компонент', caffeineMg: 80 });
  const berry = add(tags, { name: 'Ягодный', color: '#d946ef' });
  const sport = add(tags, { name: 'Для спорта', color: '#12ad73' });
  add(drinks, { legacyId: 1, name: 'Volt Citrus', flavor: 'цитрус', caffeineMg: 80, volumeMl: 330, price: 129, year: 2022, sugarFree: false, brand: volt.id, category: classic.id, ingredients: [taurine.id, caffeine.id], tags: [sport.id] });
  add(drinks, { legacyId: 2, name: 'Volt Berry Zero', flavor: 'ягоды', caffeineMg: 120, volumeMl: 500, price: 179, year: 2023, sugarFree: true, brand: volt.id, category: zero.id, ingredients: [caffeine.id], tags: [berry.id] });
  add(drinks, { legacyId: 3, name: 'Pulse Focus', flavor: 'лайм', caffeineMg: 160, volumeMl: 330, price: 199, year: 2021, sugarFree: true, brand: pulse.id, category: focus.id, ingredients: [taurine.id, caffeine.id], tags: [sport.id] });
  add(drinks, { legacyId: 4, name: 'Pulse Tropical', flavor: 'манго', caffeineMg: 100, volumeMl: 500, price: 189, year: 2020, sugarFree: false, brand: pulse.id, category: classic.id, ingredients: [taurine.id], tags: [berry.id] });
  add(warehouses, { name: 'Основной склад', address: 'Москва, ул. Энергетическая, 10' });
  add(warehouses, { name: 'Склад доставки', address: 'Москва, проезд Бодрящий, 4' });
  const seedUser = (username, email, password, name, role) => {
    const user = new Record(users, { username, email, emailVisibility: true, name, role, password, passwordConfirm: password, verified: true });
    app.save(user);
  };
  seedUser('reader', 'reader@volt.test', 'Reader123!', 'Иван Покупатель', 'CUSTOMER');
  seedUser('manager', 'manager@volt.test', 'Manager123!', 'Ольга Менеджер', 'MANAGER');
  seedUser('admin', 'admin@volt.test', 'Admin123!', 'Администратор Volt', 'ADMIN');
}, (app) => {
  ['promotions', 'reviews', 'order_items', 'orders', 'loyalty_cards', 'stock', 'warehouses', 'drinks', 'tags', 'ingredients', 'categories', 'brands', 'app_users'].forEach((name) => {
    try { app.delete(app.findCollectionByNameOrId(name)); } catch (_) {}
  });
});
