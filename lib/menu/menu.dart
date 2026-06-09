import 'dart:io';
import 'dart:isolate';

import '../exceptions/exceptions.dart';
import '../models/computer.dart';
import '../models/enums.dart';
import '../repository/repository.dart';
import '../services/computer_service.dart';
import '../services/logger_service.dart';

class Menu {
  final ComputerService _service;
  final Repository<Computer> _repository;
  final LoggerService _loggerService;

  Menu(this._service, this._repository, this._loggerService);

  Future<void> run() async {
    _addTestData();

    while (true) {
      _printHeader();
      _printMenu();
      _printStatusBar();

      final choice = stdin.readLineSync()?.trim() ?? '';

      try {
        final stop = await _handleChoice(choice);
        if (stop) break;
      } on ValidationException catch (e) {
        print('Ошибка: ${e.message}');
      } on NotFoundException catch (e) {
        print('Ошибка: ${e.message}');
      } catch (e) {
        print('Неизвестная ошибка: $e');
      }
    }
  }

  void _printHeader() {
    print('=== КОМПЬЮТЕРНЫЙ КЛУБ ===');
  }

  void _printMenu() {
    print('1. Добавить компьютер');
    print('2. Удалить компьютер (по ID)');
    print('3. Редактировать компьютер');
    print('4. Поиск компьютеров');
    print('5. Показать все (с сортировкой)');
    print('6. Статистика');
    print('7. Показать логи');
    print('8. Асинхронный отчёт (изолят)');
    print('0. Выход');
    print('Выберите действие:');
  }

  void _printStatusBar() {
    final all = _repository.getAll();
    final lastId = all.isEmpty ? 0 : all.last.id;
    print('--- Объектов: ${all.length} | Последний ID: $lastId ---');
  }

  Future<bool> _handleChoice(String choice) async {
    switch (choice) {
      case '1':
        await _addComputer();
        return false;
      case '2':
        await _removeComputer();
        return false;
      case '3':
        await _editComputer();
        return false;
      case '4':
        _searchComputers();
        return false;
      case '5':
        _showAll();
        return false;
      case '6':
        _showStats();
        return false;
      case '7':
        await _showLogs();
        return false;
      case '8':
        await _generateReport();
        return false;
      case '0':
        await _exit();
        return true;
      default:
        print('Неверный выбор. Попробуйте снова.');
        return false;
    }
  }

  Future<void> _addComputer() async {
    print('--- Добавление компьютера ---');

    print('Название:');
    final name = stdin.readLineSync()?.trim() ?? '';
    if (name.isEmpty) {
      throw ValidationException('Название не может быть пустым');
    }

    print('Цена за час (руб):');
    final priceInput = stdin.readLineSync()?.trim() ?? '';
    final price = double.tryParse(priceInput);
    if (price == null || price < 0) {
      throw ValidationException('Некорректная цена');
    }

    print('Доступен (да/нет):');
    final available = stdin.readLineSync()?.trim()?.toLowerCase() ?? '';
    final isAvailable =
        available == 'да' || available == 'yes' || available == 'true';

    print('Категория (игровой/офисный/vr):');
    final categoryInput = stdin.readLineSync()?.trim() ?? '';
    ComputerCategory category;
    try {
      category = ComputerCategory.fromString(categoryInput);
    } catch (_) {
      throw ValidationException('Некорректная категория');
    }

    print('Статус (свободен/занят/обслуживание):');
    final statusInput = stdin.readLineSync()?.trim() ?? '';
    ComputerStatus status;
    try {
      status = ComputerStatus.fromString(statusInput);
    } catch (_) {
      throw ValidationException('Некорректный статус');
    }

    print('Описание (необязательно):');
    final description = stdin.readLineSync()?.trim();
    final desc = description?.isEmpty == true ? null : description;

    final computer = Computer(
      id: 0,
      name: name,
      pricePerHour: price,
      isAvailable: isAvailable,
      category: category,
      status: status,
      description: desc,
    );

    await _service.add(computer);
    print('Компьютер добавлен!');
  }

  Future<void> _removeComputer() async {
    print('--- Удаление компьютера ---');
    print('Введите ID компьютера:');
    final idInput = stdin.readLineSync()?.trim() ?? '';
    final id = int.tryParse(idInput);
    if (id == null) {
      throw ValidationException('Некорректный ID');
    }

    await _service.remove(id);
    print('Компьютер удалён!');
  }

  Future<void> _editComputer() async {
    print('--- Редактирование компьютера ---');
    print('Введите ID компьютера:');
    final idInput = stdin.readLineSync()?.trim() ?? '';
    final id = int.tryParse(idInput);
    if (id == null) {
      throw ValidationException('Некорректный ID');
    }

    final existing = _repository.getById(id);
    print('Оставьте поле пустым, чтобы оставить без изменений.');

    print('Название (${existing.name}):');
    final name = stdin.readLineSync()?.trim();
    final newName = (name != null && name.isNotEmpty) ? name : existing.name;

    print('Цена за час (${existing.pricePerHour}):');
    final priceInput = stdin.readLineSync()?.trim();
    final newPrice = (priceInput != null && priceInput.isNotEmpty)
        ? (double.tryParse(priceInput) ?? existing.pricePerHour)
        : existing.pricePerHour;

    print('Доступен (${existing.isAvailable ? 'да' : 'нет'}):');
    final availableInput = stdin.readLineSync()?.trim()?.toLowerCase();
    final newAvailable = (availableInput != null && availableInput.isNotEmpty)
        ? (availableInput == 'да' ||
            availableInput == 'yes' ||
            availableInput == 'true')
        : existing.isAvailable;

    print('Категория (${existing.category}):');
    final categoryInput = stdin.readLineSync()?.trim();
    final newCategory = (categoryInput != null && categoryInput.isNotEmpty)
        ? ComputerCategory.fromString(categoryInput)
        : existing.category;

    print('Статус (${existing.status}):');
    final statusInput = stdin.readLineSync()?.trim();
    final newStatus = (statusInput != null && statusInput.isNotEmpty)
        ? ComputerStatus.fromString(statusInput)
        : existing.status;

    print('Описание (${existing.description ?? 'нет'}):');
    final descInput = stdin.readLineSync()?.trim();
    final newDesc = (descInput != null && descInput.isNotEmpty)
        ? descInput
        : existing.description;

    final updated = existing.copyWith(
      name: newName,
      pricePerHour: newPrice,
      isAvailable: newAvailable,
      category: newCategory,
      status: newStatus,
      description: newDesc,
    );

    await _service.update(id, updated);
    print('Компьютер обновлён!');
  }

  void _searchComputers() {
    print('--- Поиск компьютеров ---');
    print('Введите текст для поиска:');
    final query = stdin.readLineSync()?.trim()?.toLowerCase() ?? '';

    if (query.isEmpty) {
      print('Запрос пуст.');
      return;
    }

    final results = _repository.getAll().where((c) {
      return c.name.toLowerCase().contains(query) ||
          (c.description?.toLowerCase().contains(query) ?? false) ||
          c.category.name.contains(query) ||
          c.status.name.contains(query);
    }).toList();

    if (results.isEmpty) {
      print('Ничего не найдено.');
    } else {
      print('Найдено компьютеров: ${results.length}');
      for (final c in results) {
        print(
            '  #${c.id} | ${c.name} | ${c.pricePerHour}руб/ч | ${c.status} | ${c.category}');
      }
    }
    _loggerService.log(
        ActionType.search, 'Поиск: "$query" (найдено: ${results.length})');
  }

  void _showAll() {
    print('--- Все компьютеры ---');
    final all = _repository.getAll();

    if (all.isEmpty) {
      print('Коллекция пуста.');
      return;
    }

    final sorted = List<Computer>.from(all);
    sorted.sort((a, b) => a.name.compareTo(b.name));

    print(
        '${'ID'.padRight(4)} | ${'Название'.padRight(20)} | ${'Цена/ч'.padRight(8)} | ${'Статус'.padRight(12)} | ${'Категория'.padRight(10)} | ${'Доступен'.padRight(8)}');
    print(
        '${'-' * 4} | ${'-' * 20} | ${'-' * 8} | ${'-' * 12} | ${'-' * 10} | ${'-' * 8}');

    for (final c in sorted) {
      final idStr = c.id.toString().padRight(4);
      final nameStr = c.name.padRight(20);
      final priceStr = c.pricePerHour.toStringAsFixed(2).padRight(8);
      final statusStr = c.status.toString().padRight(12);
      final catStr = c.category.toString().padRight(10);
      final availStr = (c.isAvailable ? 'Да' : 'Нет').padRight(8);
      print('$idStr | $nameStr | $priceStr | $statusStr | $catStr | $availStr');
    }

    _loggerService.log(
        ActionType.list, 'Просмотр списка (${all.length} компьютеров)');
  }

  void _showStats() {
    print('--- Статистика ---');
    final all = _repository.getAll();

    if (all.isEmpty) {
      print('Коллекция пуста.');
      return;
    }

    final total = all.length;
    final available = all.where((c) => c.isAvailable).length;
    final occupied =
        all.where((c) => c.status == ComputerStatus.occupied).length;
    final free = all.where((c) => c.status == ComputerStatus.free).length;
    final maintenance =
        all.where((c) => c.status == ComputerStatus.maintenance).length;
    final gaming =
        all.where((c) => c.category == ComputerCategory.gaming).length;
    final office =
        all.where((c) => c.category == ComputerCategory.office).length;
    final vr = all.where((c) => c.category == ComputerCategory.vr).length;
    final avgPrice = all.fold(0.0, (sum, c) => sum + c.pricePerHour) / total;

    print('Всего компьютеров: $total');
    print('Доступно: $available');
    print('Занято: $occupied');
    print('Свободно: $free');
    print('На обслуживании: $maintenance');
    print('Игровых: $gaming');
    print('Офисных: $office');
    print('VR: $vr');
    print('Средняя цена за час: ${avgPrice.toStringAsFixed(2)} руб');

    _loggerService.log(ActionType.stats, 'Просмотр статистики');
  }

  Future<void> _showLogs() async {
    print('--- Последние логи ---');
    try {
      final lines = await _loggerService.getLastLines(20);
      if (lines.isEmpty) {
        print('Логов нет.');
      } else {
        for (final line in lines) {
          print(line);
        }
      }
    } on LogFileException catch (e) {
      print('Ошибка: ${e.message}');
    }
    _loggerService.log(ActionType.viewLogs, 'Просмотр логов');
  }

  Future<void> _generateReport() async {
    print('Отчёт генерируется...');

    try {
      await _loggerService.copyLogTo('logs_backup.txt');
      print('Лог-файл скопирован в logs_backup.txt (openRead/openWrite)');
    } catch (e) {
      print('Копирование лога не удалось: $e');
    }

    final receivePort = ReceivePort();
    final computers = _repository.getAll();

    await Isolate.spawn(_reportIsolateEntry, {
      'sendPort': receivePort.sendPort,
      'computers': computers.map((c) => c.toMap()).toList(),
    });

    final report = await receivePort.first as String;

    print('--- Асинхронный отчёт ---');
    print(report);

    _loggerService.log(ActionType.report, 'Сгенерирован отчёт');
  }

  static void _reportIsolateEntry(Map<String, dynamic> params) {
    final sendPort = params['sendPort'] as SendPort;
    final computersData = params['computers'] as List<dynamic>;

    final computers = computersData
        .map((m) => Computer.fromMap(m as Map<String, dynamic>))
        .toList();

    final total = computers.length;
    final totalRevenue =
        computers.fold(0.0, (sum, c) => sum + c.pricePerHour * 8);
    final gamingCount =
        computers.where((c) => c.category == ComputerCategory.gaming).length;
    final availableForWork = computers
        .where((c) => c.isAvailable && c.status == ComputerStatus.free)
        .length;

    final report = StringBuffer();
    report.writeln('Всего ПК: $total');
    report.writeln(
        'Потенциальная выручка за 8ч: ${totalRevenue.toStringAsFixed(2)} руб');
    report.writeln('Игровых ПК: $gamingCount');
    report.writeln('Доступно для работы: $availableForWork');

    if (computers.isNotEmpty) {
      final byCategory = <String, int>{};
      for (final c in computers) {
        byCategory[c.category.toString()] =
            (byCategory[c.category.toString()] ?? 0) + 1;
      }
      report.writeln('Распределение по категориям: $byCategory');
    }

    sendPort.send(report.toString());
  }

  void _addTestData() {
    if (_repository.getAll().isNotEmpty) return;

    final testData = [
      Computer(
        id: 0,
        name: 'RTX-4090 Ultra',
        pricePerHour: 350,
        isAvailable: true,
        category: ComputerCategory.gaming,
        status: ComputerStatus.free,
        description: 'Флагманский игровой ПК',
      ),
      Computer(
        id: 0,
        name: 'Office Pro',
        pricePerHour: 150,
        isAvailable: true,
        category: ComputerCategory.office,
        status: ComputerStatus.free,
        description: null,
      ),
      Computer(
        id: 0,
        name: 'VR Station',
        pricePerHour: 500,
        isAvailable: false,
        category: ComputerCategory.vr,
        status: ComputerStatus.occupied,
        description: 'VR-стенд с полным комплектом',
      ),
      Computer(
        id: 0,
        name: 'RTX-4060 Mid',
        pricePerHour: 250,
        isAvailable: true,
        category: ComputerCategory.gaming,
        status: ComputerStatus.free,
        description: null,
      ),
      Computer(
        id: 0,
        name: 'Workstation',
        pricePerHour: 200,
        isAvailable: true,
        category: ComputerCategory.office,
        status: ComputerStatus.maintenance,
        description: 'На обслуживании до пятницы',
      ),
    ];

    for (final c in testData) {
      final withId = c.copyWith(id: _repository.nextId);
      _repository.add(withId);
    }
  }

  Future<void> _exit() async {
    await _service.saveToFile();
    _loggerService.log(ActionType.exit, 'Приложение завершено');
    _loggerService.dispose();
    print('До свидания!');
  }
}
