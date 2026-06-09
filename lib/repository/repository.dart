import '../exceptions/exceptions.dart';
import '../models/identifiable.dart';
import '../storage/binary_storage.dart';

class Repository<T extends Identifiable> {
  final Map<int, T> _items = {};
  final BinaryStorage<T> _storage;
  int _nextId = 1;

  Repository(this._storage);

  int get nextId => _nextId;
  int get count => _items.length;

  T add(T item) {
    _items[item.id] = item;
    if (item.id >= _nextId) {
      _nextId = item.id + 1;
    }
    return item;
  }

  T getById(int id) {
    if (!_items.containsKey(id)) {
      throw NotFoundException('Объект с ID=$id не найден');
    }
    return _items[id]!;
  }

  T update(int id, T item) {
    if (!_items.containsKey(id)) {
      throw NotFoundException('Объект с ID=$id не найден');
    }
    _items[id] = item;
    return item;
  }

  void remove(int id) {
    if (!_items.containsKey(id)) {
      throw NotFoundException('Объект с ID=$id не найден');
    }
    _items.remove(id);
  }

  List<T> getAll() {
    return _items.values.toList();
  }

  Future<void> loadAll(List<T> items) {
    _items.clear();
    _nextId = 1;
    for (final item in items) {
      _items[item.id] = item;
      if (item.id >= _nextId) {
        _nextId = item.id + 1;
      }
    }
    return Future.value();
  }

  Future<void> loadFromStorage() async {
    _items.clear();
    _nextId = 1;
    final loaded = await _storage.load();
    for (final item in loaded) {
      _items[item.id] = item;
      if (item.id >= _nextId) {
        _nextId = item.id + 1;
      }
    }
  }

  Future<void> saveToStorage() async {
    await _storage.save(_items.values.toList());
  }
}
