import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../models/catalog_models.dart';
import '../state/catalog_notifier.dart';
import '../widgets/entity_table.dart';
import '../auth/auth_notifier.dart';
import '../auth/auth_models.dart';
import '../widgets/catalog_states.dart';
import '../widgets/role_action.dart';

class CatalogScreen extends StatefulWidget {
  final bool showBrands;
  const CatalogScreen({super.key, this.showBrands = false});
  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final search = TextEditingController();
  Timer? _urlTimer;
  @override
  void dispose() {
    search.dispose();
    _urlTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = context.watch<CatalogNotifier>();
    final auth = context.watch<AuthNotifier>();
    final q = n.query;
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 600;
    final medium = width >= 600 && width < 1000;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xff12ad73),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.bolt, color: Colors.white),
            ),
            const SizedBox(width: 12),
            const Text(
              'VOLT',
              style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2),
            ),
            const SizedBox(width: 10),
            Text(
              widget.showBrands ? 'Производители' : 'Каталог',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            ),
          ],
        ),
        actions: [
          if (!compact)
            RoleAction(
              allowed: !widget.showBrands && auth.has(Role.librarian),
              child: FilledButton.icon(
                onPressed: () => context.go('/drinks/new'),
                icon: const Icon(Icons.add),
                label: const Text('Добавить'),
              ),
            ),
          if (!compact) ...[
            TextButton.icon(
              onPressed: () => context.go('/drinks'),
              icon: const Icon(Icons.local_drink_outlined),
              label: const Text('Напитки'),
            ),
            TextButton.icon(
              onPressed: () => context.go('/calendar'),
              icon: const Icon(Icons.calendar_month_outlined),
              label: const Text('Календарь'),
            ),
            if (auth.has(Role.librarian))
              TextButton.icon(
                onPressed: () => context.go('/data'),
                icon: const Icon(Icons.table_chart_outlined),
                label: const Text('Данные'),
              ),
            if (auth.has(Role.admin))
              TextButton.icon(
                onPressed: () => context.go('/admin'),
                icon: const Icon(Icons.admin_panel_settings_outlined),
                label: const Text('Админ'),
              ),
            TextButton.icon(
              onPressed: auth.logout,
              icon: const Icon(Icons.logout),
              label: Text(auth.user?.name ?? 'Выйти'),
            ),
            TextButton.icon(
              onPressed: () => context.go('/brands'),
              icon: const Icon(Icons.factory_outlined),
              label: const Text('Бренды'),
            ),
          ] else
            IconButton(
              tooltip: 'Выйти',
              onPressed: auth.logout,
              icon: const Icon(Icons.logout),
            ),
          const SizedBox(width: 14),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, c) => Row(
          children: [
            if (medium) _navigationRail(context),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1400),
                  child: Padding(
                    padding: EdgeInsets.all(c.maxWidth < 700 ? 16 : 30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _header(context, n, q),
                        const SizedBox(height: 20),
                        if (!widget.showBrands) _filters(context, n, q),
                        const SizedBox(height: 16),
                        Expanded(child: _content(context, n, q, compact)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: compact ? _bottomNavigation(context) : null,
    );
  }

  Widget _navigationRail(BuildContext context) => NavigationRail(
    selectedIndex: widget.showBrands ? 1 : 0,
    onDestinationSelected: (i) => context.go(i == 0 ? '/drinks' : '/brands'),
    labelType: NavigationRailLabelType.all,
    destinations: const [
      NavigationRailDestination(
        icon: Icon(Icons.local_drink_outlined),
        selectedIcon: Icon(Icons.local_drink),
        label: Text('Напитки'),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.factory_outlined),
        selectedIcon: Icon(Icons.factory),
        label: Text('Бренды'),
      ),
    ],
  );

  Widget _bottomNavigation(BuildContext context) => NavigationBar(
    selectedIndex: widget.showBrands ? 1 : 0,
    onDestinationSelected: (i) => context.go(i == 0 ? '/drinks' : '/brands'),
    destinations: const [
      NavigationDestination(
        icon: Icon(Icons.local_drink_outlined),
        selectedIcon: Icon(Icons.local_drink),
        label: 'Напитки',
      ),
      NavigationDestination(
        icon: Icon(Icons.factory_outlined),
        selectedIcon: Icon(Icons.factory),
        label: 'Бренды',
      ),
    ],
  );

  Widget _header(BuildContext context, CatalogNotifier n, CatalogQuery q) =>
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.showBrands
                      ? 'Производители'
                      : 'Каталог энергетических напитков',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  widget.showBrands
                      ? 'Бренды и производители коллекции'
                      : 'Подберите напиток по вкусу, составу и формату',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          if (!widget.showBrands && n.selected.isNotEmpty)
            FilledButton.icon(
              onPressed: () => _confirmDelete(context, n),
              icon: const Icon(Icons.delete_outline),
              label: Text('Удалить выбранные (${n.selected.length})'),
            ),
        ],
      );
  Widget _filters(BuildContext context, CatalogNotifier n, CatalogQuery q) =>
      Card(
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 260,
                child: TextField(
                  controller: search,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Поиск по названию или бренду',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) {
                    _urlTimer?.cancel();
                    _urlTimer = Timer(
                      const Duration(milliseconds: 350),
                      () =>
                          n.updateQuery(q.copyWith(search: v), debounce: false),
                    );
                  },
                ),
              ),
              DropdownButton<String?>(
                value: q.category,
                hint: const Text('Категория'),
                items: [null, 'Классический', 'Без сахара', 'Функциональный']
                    .map(
                      (x) => DropdownMenuItem<String?>(
                        value: x,
                        child: Text(x ?? 'Все категории'),
                      ),
                    )
                    .toList(),
                onChanged: (v) => n.updateQuery(q.copyWith(category: v)),
              ),
              DropdownButton<String?>(
                value: q.brand,
                hint: const Text('Бренд'),
                items:
                    [
                          null,
                          'Volt Labs',
                          'North Star',
                          'Ridge Fuel',
                          'Pulse Works',
                        ]
                        .map(
                          (x) => DropdownMenuItem<String?>(
                            value: x,
                            child: Text(x ?? 'Все бренды'),
                          ),
                        )
                        .toList(),
                onChanged: (v) => n.updateQuery(q.copyWith(brand: v)),
              ),
              FilterChip(
                label: const Text('Показывать удалённые'),
                selected: q.includeDeleted,
                onSelected: (v) => n.updateQuery(q.copyWith(includeDeleted: v)),
              ),
              if (q.search.isNotEmpty || q.category != null || q.brand != null)
                TextButton(
                  onPressed: () {
                    search.clear();
                    n.updateQuery(const CatalogQuery());
                  },
                  child: const Text('Сбросить'),
                ),
            ],
          ),
        ),
      );
  Widget _content(
    BuildContext context,
    CatalogNotifier n,
    CatalogQuery q,
    bool compact,
  ) {
    if (n.status == LoadStatus.loading) {
      return const CatalogLoading();
    }
    if (n.status == LoadStatus.error) {
      return CatalogError(
        message: n.error ?? 'Сервер недоступен',
        onRetry: n.load,
      );
    }
    final items = widget.showBrands ? n.brands : n.drinks;
    if (items.items.isEmpty) {
      return const CatalogEmpty();
    }
    return Column(
      children: [
        Expanded(
          child: compact
              ? _cards(n, q)
              : widget.showBrands
              ? _brandTable(n, q)
              : _drinkTable(n, q),
        ),
        const SizedBox(height: 12),
        _pager(n, widget.showBrands ? n.brands : n.drinks, q),
      ],
    );
  }

  Widget _drinkTable(CatalogNotifier n, CatalogQuery q) =>
      EntityTable<EnergyDrink>(
        items: n.drinks.items,
        idOf: (x) => x.id,
        selected: n.selected,
        onToggle: n.toggle,
        sortField: q.sort,
        ascending: q.ascending,
        onSort: (f) => n.updateQuery(
          q.copyWith(sort: f, ascending: f == q.sort ? !q.ascending : true),
        ),
        columns: [
          TableColumnSpec(
            label: 'Напиток',
            sortField: 'name',
            build: (x) => Text(
              x.name,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          TableColumnSpec(label: 'Бренд', build: (x) => Text(x.brand)),
          TableColumnSpec(label: 'Категория', build: (x) => Text(x.category)),
          TableColumnSpec(
            label: 'Кофеин',
            sortField: 'caffeine',
            numeric: true,
            build: (x) => Text('${x.caffeine} мг'),
          ),
          TableColumnSpec(
            label: 'Цена',
            sortField: 'price',
            numeric: true,
            build: (x) => Text('${x.price.toStringAsFixed(0)} ₽'),
          ),
          TableColumnSpec(
            label: 'Год',
            sortField: 'year',
            numeric: true,
            build: (x) => Text('${x.year}'),
          ),
        ],
        actions: (x) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!x.isDeleted)
              IconButton(
                tooltip: 'Изменить',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => context.go('/drinks/${x.id}/edit'),
              ),
            IconButton(
              tooltip: x.isDeleted ? 'Восстановить' : 'Удалить',
              icon: Icon(x.isDeleted ? Icons.restore : Icons.delete_outline),
              onPressed: () =>
                  x.isDeleted ? n.restore(x.id) : n.softDelete(x.id),
            ),
          ],
        ),
      );
  Widget _brandTable(CatalogNotifier n, CatalogQuery q) => EntityTable<Brand>(
    items: n.brands.items,
    idOf: (x) => x.id,
    sortField: q.sort,
    ascending: q.ascending,
    onSort: (f) => n.updateQuery(
      q.copyWith(sort: f, ascending: f == q.sort ? !q.ascending : true),
    ),
    columns: [
      TableColumnSpec(
        label: 'Бренд',
        sortField: 'name',
        build: (x) => Text(
          x.name,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      TableColumnSpec(label: 'Страна', build: (x) => Text(x.country)),
      TableColumnSpec(
        label: 'Год основания',
        sortField: 'founded',
        numeric: true,
        build: (x) => Text('${x.founded}'),
      ),
      TableColumnSpec(
        label: 'Позиций',
        sortField: 'products',
        numeric: true,
        build: (x) => Text('${x.products}'),
      ),
    ],
  );
  Widget _cards(CatalogNotifier n, CatalogQuery q) => ListView.separated(
    itemCount: widget.showBrands
        ? n.brands.items.length
        : n.drinks.items.length,
    separatorBuilder: (_, __) => const SizedBox(height: 10),
    itemBuilder: (context, i) {
      if (widget.showBrands) {
        final x = n.brands.items[i];
        return Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.factory_outlined)),
            title: Text(
              x.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text('${x.country} • с ${x.founded} года'),
            trailing: Text('${x.products} поз.'),
          ),
        );
      }
      final x = n.drinks.items[i];
      return Card(
        child: ListTile(
          leading: const CircleAvatar(
            backgroundColor: Color(0xff12ad73),
            child: Icon(Icons.bolt, color: Colors.white),
          ),
          title: Text(
            x.name,
            style: const TextStyle(fontWeight: FontWeight.bold),
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text('${x.brand} • ${x.flavor} • ${x.caffeine} мг'),
          trailing: Text('${x.price.toStringAsFixed(0)} ₽'),
        ),
      );
    },
  );
  Widget _pager(CatalogNotifier n, PageResult result, CatalogQuery q) => Row(
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      Text('Всего: ${result.total}'),
      const SizedBox(width: 20),
      DropdownButton<int>(
        value: q.size,
        items: [10, 25, 50]
            .map((x) => DropdownMenuItem(value: x, child: Text('$x / стр.')))
            .toList(),
        onChanged: (v) => n.updateQuery(q.copyWith(size: v)),
      ),
      IconButton(
        tooltip: 'Первая',
        onPressed: result.hasPrevious
            ? () => n.updateQuery(q.copyWith(page: 1))
            : null,
        icon: const Icon(Icons.first_page),
      ),
      IconButton(
        onPressed: result.hasPrevious
            ? () => n.updateQuery(q.copyWith(page: q.page - 1))
            : null,
        icon: const Icon(Icons.chevron_left),
      ),
      Text('${result.page} / ${result.totalPages}'),
      IconButton(
        onPressed: result.hasNext
            ? () => n.updateQuery(q.copyWith(page: q.page + 1))
            : null,
        icon: const Icon(Icons.chevron_right),
      ),
      IconButton(
        tooltip: 'Последняя',
        onPressed: result.hasNext
            ? () => n.updateQuery(q.copyWith(page: result.totalPages))
            : null,
        icon: const Icon(Icons.last_page),
      ),
    ],
  );
  Future<void> _confirmDelete(BuildContext context, CatalogNotifier n) async {
    if (await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text('Удалить выбранные записи?'),
            content: const Text(
              'Записи будут скрыты из каталога. Их можно будет восстановить.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: const Text('Отмена'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(c, true),
                child: const Text('Удалить'),
              ),
            ],
          ),
        ) ??
        false) {
      await n.deleteSelected();
    }
  }
}
