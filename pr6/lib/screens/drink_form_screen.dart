import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../models/catalog_models.dart';
import '../state/catalog_notifier.dart';
import '../validation/validators.dart';
import '../core/api_exceptions.dart';

class DrinkFormScreen extends StatefulWidget {
  final int? id;
  const DrinkFormScreen({super.key, this.id});
  bool get editing => id != null;
  @override
  State<DrinkFormScreen> createState() => _DrinkFormScreenState();
}

class _DrinkFormScreenState extends State<DrinkFormScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final flavor = TextEditingController();
  final caffeine = TextEditingController();
  final volume = TextEditingController();
  final price = TextEditingController();
  final year = TextEditingController();
  String brand = 'Volt Labs';
  String category = 'Классический';
  bool sugarFree = false;
  bool loading = false;
  Map<String, String> serverErrors = {};
  @override
  void initState() {
    super.initState();
    if (widget.id != null) _load();
  }

  Future<void> _load() async {
    final x = await context.read<CatalogNotifier>().repository.findDrinkById(
      widget.id!,
    );
    if (x == null || !mounted) return;
    name.text = x.name;
    flavor.text = x.flavor;
    caffeine.text = '${x.caffeine}';
    volume.text = '${x.volume}';
    price.text = x.price.toStringAsFixed(0);
    year.text = '${x.year}';
    setState(() {
      brand = x.brand;
      category = x.category;
      sugarFree = x.sugarFree;
    });
  }

  @override
  void dispose() {
    name.dispose();
    flavor.dispose();
    caffeine.dispose();
    volume.dispose();
    price.dispose();
    year.dispose();
    super.dispose();
  }

  String? _error(String field, String? local) => serverErrors[field] ?? local;
  Future<void> _save() async {
    setState(() => serverErrors = {});
    if (!(form.currentState?.validate() ?? false)) return;
    setState(() => loading = true);
    final item = EnergyDrink(
      id: widget.id ?? 0,
      name: name.text.trim(),
      brand: brand,
      flavor: flavor.text.trim(),
      category: category,
      caffeine: int.parse(caffeine.text),
      volume: int.parse(volume.text),
      price: double.parse(price.text),
      year: int.parse(year.text),
      sugarFree: sugarFree,
    );
    try {
      await context.read<CatalogNotifier>().saveDrink(
        item,
        editing: widget.editing,
      );
      if (mounted) context.go('/drinks');
    } on ValidationException catch (e) {
      if (mounted) setState(() => serverErrors = e.errors);
      form.currentState?.validate();
    } on ConflictException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.editing ? 'Изменить напиток' : 'Новый напиток'),
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.editing
                      ? 'Редактирование карточки'
                      : 'Добавление в каталог',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: name,
                  decoration: const InputDecoration(
                    labelText: 'Название',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      _error('name', limitedText(v, label: 'Название')),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    SizedBox(
                      width: 280,
                      child: DropdownButtonFormField<String>(
                        initialValue: brand,
                        decoration: const InputDecoration(
                          labelText: 'Бренд',
                          border: OutlineInputBorder(),
                        ),
                        items:
                            [
                                  'Volt Labs',
                                  'North Star',
                                  'Ridge Fuel',
                                  'Pulse Works',
                                ]
                                .map(
                                  (x) => DropdownMenuItem(
                                    value: x,
                                    child: Text(x),
                                  ),
                                )
                                .toList(),
                        onChanged: (v) => setState(() => brand = v!),
                      ),
                    ),
                    SizedBox(
                      width: 280,
                      child: DropdownButtonFormField<String>(
                        initialValue: category,
                        decoration: const InputDecoration(
                          labelText: 'Категория',
                          border: OutlineInputBorder(),
                        ),
                        items: ['Классический', 'Без сахара', 'Функциональный']
                            .map(
                              (x) => DropdownMenuItem(value: x, child: Text(x)),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => category = v!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: flavor,
                  decoration: const InputDecoration(
                    labelText: 'Вкус',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => limitedText(v, label: 'Вкус', max: 30),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    SizedBox(
                      width: 150,
                      child: TextFormField(
                        controller: caffeine,
                        decoration: const InputDecoration(
                          labelText: 'Кофеин, мг',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => _error(
                          'caffeine',
                          positiveNumber(v, label: 'Кофеин'),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 150,
                      child: TextFormField(
                        controller: volume,
                        decoration: const InputDecoration(
                          labelText: 'Объём, мл',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) =>
                            positiveNumber(v, label: 'Объём', max: 5000),
                      ),
                    ),
                    SizedBox(
                      width: 150,
                      child: TextFormField(
                        controller: price,
                        decoration: const InputDecoration(
                          labelText: 'Цена, ₽',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => positiveNumber(v, label: 'Цена'),
                      ),
                    ),
                    SizedBox(
                      width: 150,
                      child: TextFormField(
                        controller: year,
                        decoration: const InputDecoration(
                          labelText: 'Год',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) =>
                            positiveNumber(v, label: 'Год', max: 2100),
                      ),
                    ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Без сахара'),
                  value: sugarFree,
                  onChanged: (v) => setState(() => sugarFree = v),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: loading ? null : () => context.pop(),
                      child: const Text('Отмена'),
                    ),
                    const SizedBox(width: 12),
                    FilledButton.icon(
                      onPressed: loading ? null : _save,
                      icon: loading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(widget.editing ? 'Сохранить' : 'Добавить'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
