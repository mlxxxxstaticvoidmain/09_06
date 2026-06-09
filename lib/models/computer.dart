import 'dart:typed_data';
import 'enums.dart';
import 'identifiable.dart';

class Computer implements Identifiable {
  final int _id;
  final String _name;
  final double _pricePerHour;
  final bool _isAvailable;
  final ComputerCategory _category;
  final ComputerStatus _status;
  final String? _description;

  Computer({
    required int id,
    required String name,
    required double pricePerHour,
    required bool isAvailable,
    required ComputerCategory category,
    required ComputerStatus status,
    String? description,
  })  : _id = id,
        _name = name,
        _pricePerHour = pricePerHour,
        _isAvailable = isAvailable,
        _category = category,
        _status = status,
        _description = description;

  @override
  int get id => _id;
  String get name => _name;
  double get pricePerHour => _pricePerHour;
  bool get isAvailable => _isAvailable;
  ComputerCategory get category => _category;
  ComputerStatus get status => _status;
  String? get description => _description;

  Computer copyWith({
    int? id,
    String? name,
    double? pricePerHour,
    bool? isAvailable,
    ComputerCategory? category,
    ComputerStatus? status,
    String? description,
  }) {
    return Computer(
      id: id ?? _id,
      name: name ?? _name,
      pricePerHour: pricePerHour ?? _pricePerHour,
      isAvailable: isAvailable ?? _isAvailable,
      category: category ?? _category,
      status: status ?? _status,
      description: description ?? _description,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Computer && other._id == _id;
  }

  @override
  int get hashCode => _id.hashCode;

  Map<String, dynamic> toMap() {
    return {
      'id': _id,
      'name': _name,
      'pricePerHour': _pricePerHour,
      'isAvailable': _isAvailable,
      'category': _category.name,
      'status': _status.name,
      'description': _description,
    };
  }

  factory Computer.fromMap(Map<String, dynamic> map) {
    return Computer(
      id: map['id'] as int,
      name: map['name'] as String,
      pricePerHour: (map['pricePerHour'] as num).toDouble(),
      isAvailable: map['isAvailable'] as bool,
      category: ComputerCategory.values.byName(map['category'] as String),
      status: ComputerStatus.values.byName(map['status'] as String),
      description: map['description'] as String?,
    );
  }

  int byteSize() {
    int size = 0;
    size += 4; // id
    size += 4; // name length
    size += _name.length; // name
    size += 8; // pricePerHour
    size += 1; // isAvailable
    size += 1; // category
    size += 1; // status
    if (_description == null) {
      size += 1; // null flag
    } else {
      size += 1; // present flag
      size += 4; // description length
      size += _description!.length; // description
    }
    return size;
  }

  Uint8List toBytes() {
    final buffer = ByteData(byteSize());
    int offset = 0;

    buffer.setInt32(offset, _id, Endian.big);
    offset += 4;

    buffer.setInt32(offset, _name.length, Endian.big);
    offset += 4;
    for (int i = 0; i < _name.length; i++) {
      buffer.setUint8(offset + i, _name.codeUnitAt(i));
    }
    offset += _name.length;

    buffer.setFloat64(offset, _pricePerHour, Endian.big);
    offset += 8;

    buffer.setUint8(offset, _isAvailable ? 1 : 0);
    offset += 1;

    buffer.setUint8(offset, _category.index);
    offset += 1;

    buffer.setUint8(offset, _status.index);
    offset += 1;

    if (_description == null) {
      buffer.setUint8(offset, 0x00);
      offset += 1;
    } else {
      buffer.setUint8(offset, 0x01);
      offset += 1;
      buffer.setInt32(offset, _description!.length, Endian.big);
      offset += 4;
      for (int i = 0; i < _description!.length; i++) {
        buffer.setUint8(offset + i, _description!.codeUnitAt(i));
      }
      offset += _description!.length;
    }

    return buffer.buffer.asUint8List(0, offset);
  }

  factory Computer.fromBytes(Uint8List bytes) {
    final result = Computer.readFromBytes(bytes, 0);
    return result.item;
  }

  static ({Computer item, int bytesRead}) readFromBytes(
      Uint8List bytes, int start) {
    int offset = start;

    final id =
        ByteData.sublistView(bytes, offset, offset + 4).getInt32(0, Endian.big);
    offset += 4;

    final nameLen =
        ByteData.sublistView(bytes, offset, offset + 4).getInt32(0, Endian.big);
    offset += 4;
    final name = String.fromCharCodes(bytes.sublist(offset, offset + nameLen));
    offset += nameLen;

    final pricePerHour = ByteData.sublistView(bytes, offset, offset + 8)
        .getFloat64(0, Endian.big);
    offset += 8;

    final isAvailable = bytes[offset] == 1;
    offset += 1;

    final category = ComputerCategory.values[bytes[offset]];
    offset += 1;

    final status = ComputerStatus.values[bytes[offset]];
    offset += 1;

    final isPresent = bytes[offset];
    offset += 1;
    String? description;
    if (isPresent == 0x01) {
      final descLen = ByteData.sublistView(bytes, offset, offset + 4)
          .getInt32(0, Endian.big);
      offset += 4;
      description =
          String.fromCharCodes(bytes.sublist(offset, offset + descLen));
      offset += descLen;
    }

    return (
      item: Computer(
        id: id,
        name: name,
        pricePerHour: pricePerHour,
        isAvailable: isAvailable,
        category: category,
        status: status,
        description: description,
      ),
      bytesRead: offset - start,
    );
  }
}
