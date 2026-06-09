import 'dart:io';

import 'package:computer_club/exceptions/exceptions.dart';
import 'package:computer_club/menu/menu.dart';
import 'package:computer_club/models/computer.dart';
import 'package:computer_club/models/enums.dart';
import 'package:computer_club/repository/repository.dart';
import 'package:computer_club/services/computer_service.dart';
import 'package:computer_club/services/logger_service.dart';
import 'package:computer_club/storage/binary_storage.dart';

Future<void> main() async {
  final storage = BinaryStorage<Computer>(
    'data.bin',
    toBytes: (c) => c.toBytes(),
    fromBytes: (bytes, offset) => Computer.readFromBytes(bytes, offset),
  );

  final repository = Repository<Computer>(storage);
  final loggerService = LoggerService('logs.txt');

  await loggerService.init();

  try {
    await repository.loadFromStorage();
  } on StorageException catch (_) {
    print('Файл data.bin не найден, создан новый.');
    loggerService.log(
      ActionType.start,
      'Файл data.bin не найден, создан новый.',
    );
  } on FileSystemException catch (_) {
    print('Файл data.bin не найден, создан новый.');
    loggerService.log(
      ActionType.start,
      'Файл data.bin не найден, создан новый.',
    );
  }

  final service = ComputerService(repository, loggerService);

  loggerService.log(ActionType.start, 'Приложение запущено');

  final menu = Menu(service, repository, loggerService);
  await menu.run();
}
