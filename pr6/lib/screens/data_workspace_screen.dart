import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

const _collections = <String, String>{
  'app_users': 'Пользователи и роли',
  'brands': 'Бренды',
  'categories': 'Категории',
  'ingredients': 'Ингредиенты',
  'tags': 'Теги',
  'drinks': 'Напитки',
  'warehouses': 'Склады',
  'stock': 'Остатки',
  'loyalty_cards': 'Карты лояльности',
  'orders': 'Заказы',
  'order_items': 'Позиции заказов',
  'reviews': 'Отзывы',
  'promotions': 'Акции',
};

const _fields = <String, List<String>>{
  'app_users': ['username', 'email', 'password', 'passwordConfirm', 'name', 'role'],
  'brands': ['legacyId', 'name', 'country', 'website'],
  'categories': ['name', 'description'],
  'ingredients': ['name', 'effect', 'caffeineMg'],
  'tags': ['name', 'color'],
  'drinks': [
    'legacyId',
    'name',
    'flavor',
    'caffeineMg',
    'volumeMl',
    'price',
    'year',
    'sugarFree',
  ],
  'warehouses': ['name', 'address'],
  'stock': ['drink', 'warehouse', 'quantity', 'reserved'],
  'loyalty_cards': ['user', 'number', 'points'],
  'orders': ['user', 'status', 'total', 'address'],
  'order_items': ['order', 'drink', 'quantity', 'unitPrice'],
  'reviews': ['user', 'drink', 'rating', 'text', 'approved'],
  'promotions': ['name', 'discountPercent', 'startsAt', 'endsAt'],
};

class DataWorkspaceScreen extends StatefulWidget {
  const DataWorkspaceScreen({super.key});
  @override
  State<DataWorkspaceScreen> createState() => _DataWorkspaceScreenState();
}

class _DataWorkspaceScreenState extends State<DataWorkspaceScreen> {
  String collection = 'categories';
  List<Map<String, dynamic>> rows = [];
  bool loading = false;
  String? error;

  Dio get api => context.read<Dio>();
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final r = await api.get(
        '/collections/$collection/records',
        queryParameters: {'page': 1, 'perPage': 100, 'sort': '-created'},
      );
      setState(
        () => rows = ((r.data['items'] as List?) ?? [])
            .map((x) => Map<String, dynamic>.from(x as Map))
            .toList(),
      );
    } catch (e) {
      setState(() => error = 'Не удалось загрузить данные: $e');
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _add() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => _AddRecordDialog(
        collection: collection,
        fields: _fields[collection]!,
      ),
    );
    if (result == true) _load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Предметная область Volt'),
      actions: [
        IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
        const SizedBox(width: 12),
      ],
    ),
    body: Row(
      children: [
        SizedBox(
          width: 250,
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: _collections.entries
                .map(
                  (e) => ListTile(
                    selected: e.key == collection,
                    leading: const Icon(Icons.table_chart_outlined),
                    title: Text(e.value),
                    onTap: () {
                      setState(() => collection = e.key);
                      _load();
                    },
                  ),
                )
                .toList(),
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _collections[collection]!,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: _add,
                      icon: const Icon(Icons.add),
                      label: const Text('Добавить'),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (loading)
                  const Expanded(
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (error != null)
                  Expanded(child: Center(child: Text(error!)))
                else if (rows.isEmpty)
                  const Expanded(child: Center(child: Text('Записей пока нет')))
                else
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: _tableColumns(),
                        rows: rows.map(_tableRow).toList(),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  List<DataColumn> _tableColumns() => [
    const DataColumn(label: Text('ID')),
    ..._fields[collection]!.take(5).map((x) => DataColumn(label: Text(x))),
  ];
  DataRow _tableRow(Map<String, dynamic> row) => DataRow(
    cells: [
      DataCell(Text('${row['id'] ?? ''}')),
      ..._fields[collection]!
          .take(5)
          .map((x) => DataCell(Text('${row[x] ?? ''}'))),
    ],
  );
}

class _AddRecordDialog extends StatefulWidget {
  final String collection;
  final List<String> fields;
  const _AddRecordDialog({required this.collection, required this.fields});
  @override
  State<_AddRecordDialog> createState() => _AddRecordDialogState();
}

class _AddRecordDialogState extends State<_AddRecordDialog> {
  final values = <String, TextEditingController>{};
  bool saving = false;
  String? error;
  @override
  void initState() {
    super.initState();
    for (final f in widget.fields) {
      values[f] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (final c in values.values) {
      c.dispose();
    }
    super.dispose();
  }

  dynamic _value(String field, String value) {
    if (value.isEmpty) return null;
    if ([
      'legacyId',
      'caffeineMg',
      'volumeMl',
      'year',
      'quantity',
      'reserved',
      'points',
      'total',
      'rating',
      'discountPercent',
      'unitPrice',
    ].contains(field)) {
      return num.tryParse(value) ?? value;
    }
    if (['sugarFree', 'approved'].contains(field)) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    return value;
  }

  Future<void> _save() async {
    setState(() {
      saving = true;
      error = null;
    });
    final body = <String, dynamic>{};
    for (final e in values.entries) {
      final v = _value(e.key, e.value.text.trim());
      if (v != null) body[e.key] = v;
    }
    try {
      await context.read<Dio>().post(
        '/collections/${widget.collection}/records',
        data: body,
      );
      if (mounted) Navigator.pop(context, true);
    } on DioException catch (e) {
      setState(
        () => error = '${e.response?.data?['message'] ?? 'Ошибка сохранения'}',
      );
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Добавить: ${_collections[widget.collection]}'),
    content: SizedBox(
      width: 520,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (error != null)
              Text(
                error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ...values.entries.map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TextField(
                  controller: e.value,
                  decoration: InputDecoration(
                    labelText: e.key,
                    border: const OutlineInputBorder(),
                  ),
                  keyboardType:
                      [
                        'legacyId',
                        'caffeineMg',
                        'volumeMl',
                        'year',
                        'quantity',
                        'reserved',
                        'points',
                        'total',
                        'rating',
                        'discountPercent',
                        'unitPrice',
                      ].contains(e.key)
                      ? TextInputType.number
                      : TextInputType.text,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: saving ? null : () => Navigator.pop(context),
        child: const Text('Отмена'),
      ),
      FilledButton(
        onPressed: saving ? null : _save,
        child: Text(saving ? 'Сохранение…' : 'Сохранить'),
      ),
    ],
  );
}
