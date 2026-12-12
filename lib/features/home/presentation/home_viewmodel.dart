import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/home_repository.dart';
import '../domain/item_model.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this._repository);

  final HomeRepository _repository;

  List<ItemModel> _items = const [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _isDisposed = false;

  List<ItemModel> get items => _items;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadItems() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await _fetch();
  }

  Future<void> refreshItems() async {
    _errorMessage = null;
    await _fetch();
  }

  Future<void> _fetch() async {
    try {
      final fetched = await _repository.fetchItems();
      if (_isDisposed) return;
      _items = fetched;
      _errorMessage = null;
    } on ApiException catch (e) {
      if (_isDisposed) return;
      _errorMessage = e.message;
    } catch (_) {
      if (_isDisposed) return;
      _errorMessage = 'Failed to load items.';
    } finally {
      if (!_isDisposed) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> toggleItem(String id) async {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return;

    final previousItems = _items;
    final nextCompleted = !previousItems[index].isCompleted;
    final updated = List<ItemModel>.from(_items);
    updated[index] = updated[index].copyWith(isCompleted: nextCompleted);
    _items = updated;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.toggleItem(id, isCompleted: nextCompleted);
    } on ApiException catch (e) {
      if (_isDisposed) return;
      _items = previousItems;
      _errorMessage = e.message;
      notifyListeners();
    } catch (_) {
      if (_isDisposed) return;
      _items = previousItems;
      _errorMessage = 'Failed to update item.';
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
