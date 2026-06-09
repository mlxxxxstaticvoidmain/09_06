enum ComputerCategory {
  gaming,
  office,
  vr;

  @override
  String toString() {
    switch (this) {
      case ComputerCategory.gaming:
        return 'Игровой';
      case ComputerCategory.office:
        return 'Офисный';
      case ComputerCategory.vr:
        return 'VR';
    }
  }

  static ComputerCategory fromString(String value) {
    switch (value.toLowerCase()) {
      case 'игровой':
        return ComputerCategory.gaming;
      case 'офисный':
        return ComputerCategory.office;
      case 'vr':
        return ComputerCategory.vr;
      default:
        return ComputerCategory.gaming;
    }
  }
}

enum ComputerStatus {
  free,
  occupied,
  maintenance;

  @override
  String toString() {
    switch (this) {
      case ComputerStatus.free:
        return 'Свободен';
      case ComputerStatus.occupied:
        return 'Занят';
      case ComputerStatus.maintenance:
        return 'Обслуживание';
    }
  }

  static ComputerStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'свободен':
        return ComputerStatus.free;
      case 'занят':
        return ComputerStatus.occupied;
      case 'обслуживание':
        return ComputerStatus.maintenance;
      default:
        return ComputerStatus.free;
    }
  }
}

enum ActionType {
  start,
  add,
  delete,
  edit,
  search,
  list,
  stats,
  viewLogs,
  report,
  exit,
  error;

  @override
  String toString() {
    return name.toUpperCase();
  }
}
