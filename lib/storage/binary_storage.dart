import 'dart:io';
import 'dart:typed_data';

import '../exceptions/exceptions.dart';

typedef Serializer<T> = Uint8List Function(T item);
typedef Deserializer<T> = ({T item, int bytesRead}) Function(
    Uint8List bytes, int offset);

class BinaryStorage<T> {
  final String filePath;
  final Serializer<T> toBytes;
  final Deserializer<T> fromBytes;

  BinaryStorage(
    this.filePath, {
    required this.toBytes,
    required this.fromBytes,
  });

  Future<void> save(List<T> items) async {
    final countBuffer = ByteData(4);
    countBuffer.setInt32(0, items.length, Endian.big);

    final allBytes = <int>[];
    allBytes.addAll(countBuffer.buffer.asUint8List(0, 4));

    for (final item in items) {
      final recordBytes = toBytes(item);
      allBytes.addAll(recordBytes);
    }

    try {
      await File(filePath).writeAsBytes(Uint8List.fromList(allBytes));
    } catch (e) {
      throw StorageException('Ошибка сохранения файла: $e');
    }
  }

  Future<List<T>> load() async {
    final file = File(filePath);

    if (!await file.exists()) {
      throw StorageException('Файл $filePath не найден');
    }

    Uint8List bytes;
    try {
      bytes = await file.readAsBytes();
    } catch (e) {
      throw StorageException('Ошибка загрузки файла: $e');
    }

    if (bytes.length < 4) {
      return [];
    }

    final count = ByteData.sublistView(bytes, 0, 4).getInt32(0, Endian.big);
    final items = <T>[];
    int offset = 4;

    for (int i = 0; i < count && offset < bytes.length; i++) {
      final result = fromBytes(bytes, offset);
      items.add(result.item);
      offset += result.bytesRead;
    }

    return items;
  }
}
