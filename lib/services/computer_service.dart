import '../models/computer.dart';
import '../models/enums.dart';
import '../repository/repository.dart';
import 'logger_service.dart';

class ComputerService {
  final Repository<Computer> _repository;
  final LoggerService _loggerService;

  ComputerService(this._repository, this._loggerService);

  Repository<Computer> get repository => _repository;

  Future<Computer> add(Computer computer) async {
    final added = computer.copyWith(id: _repository.nextId);
    _repository.add(added);
    await _repository.saveToStorage();
    _loggerService.log(ActionType.add, 'Добавлен компьютер ID=${added.id} ("${added.name}")');
    return added;
  }

  Future<Computer> update(int id, Computer computer) async {
    final updated = _repository.update(id, computer);
    await _repository.saveToStorage();
    _loggerService.log(ActionType.edit, 'Изменён компьютер ID=$id');
    return updated;
  }

  Future<void> remove(int id) async {
    final computer = _repository.getById(id);
    _repository.remove(id);
    await _repository.saveToStorage();
    _loggerService.log(ActionType.delete, 'Удалён компьютер ID=$id ("${computer.name}")');
  }

  Future<void> saveToFile() async {
    try {
      await _repository.saveToStorage();
    } catch (e) {
      _loggerService.log(ActionType.error, 'Ошибка сохранения файла: $e');
    }
  }
}
