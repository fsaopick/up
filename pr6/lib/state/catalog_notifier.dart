import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/catalog_models.dart';
import '../repositories/api_repository.dart';

enum LoadStatus { idle, loading, success, error }

class CatalogNotifier extends ChangeNotifier {
  final CatalogRepository repository;
  CatalogNotifier(this.repository);
  CatalogQuery _query = const CatalogQuery();
  PageResult<EnergyDrink> _drinks = PageResult<EnergyDrink>.empty();
  PageResult<Brand> _brands = PageResult<Brand>.empty();
  LoadStatus status = LoadStatus.idle;
  String? error;
  final Set<int> selected = {};
  Timer? _timer;
  CatalogQuery get query => _query;
  PageResult<EnergyDrink> get drinks => _drinks;
  PageResult<Brand> get brands => _brands;
  Future<void> load() async {
    status = LoadStatus.loading;
    error = null;
    notifyListeners();
    try {
      _drinks = await repository.findDrinks(_query);
      _brands = await repository.findBrands(_query);
      status = LoadStatus.success;
    } catch (e) {
      error = e.toString();
      status = LoadStatus.error;
    }
    notifyListeners();
  }

  void updateQuery(CatalogQuery q, {bool debounce = false}) {
    _query = q;
    selected.clear();
    if (debounce) {
      _timer?.cancel();
      _timer = Timer(const Duration(milliseconds: 350), load);
    } else {
      load();
    }
    notifyListeners();
  }

  void toggle(int id) {
    selected.contains(id) ? selected.remove(id) : selected.add(id);
    notifyListeners();
  }

  Future<void> deleteSelected() async {
    await repository.deleteManyDrinks(selected.toList());
    selected.clear();
    await load();
  }

  Future<void> softDelete(int id) async {
    await repository.softDeleteDrink(id);
    await load();
  }

  Future<void> hardDelete(int id) async {
    await repository.hardDeleteDrink(id);
    await load();
  }

  Future<void> restore(int id) async {
    await repository.restoreDrink(id);
    await load();
  }

  Future<void> saveDrink(EnergyDrink drink, {bool editing = false}) async {
    if (editing) {
      await repository.updateDrink(drink);
    } else {
      await repository.createDrink(drink);
    }
    await load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
