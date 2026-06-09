# Компьютерный клуб

Консольное приложение на языке Dart для управления коллекцией компьютеров компьютерного клуба.

## Предметная область и сущность

### Computer (Компьютер)

Сущность описывает рабочую станцию в компьютерном клубе.

| Поле | Тип | Описание |
|------|-----|----------|
| id | int | Уникальный идентификатор (автоинкрементный) |
| name | String | Название компьютера |
| pricePerHour | double | Цена за час использования (руб) |
| isAvailable | bool | Доступен ли для бронирования |
| category | ComputerCategory | Категория компьютера (игровой, офисный, VR) |
| status | ComputerStatus | Текущий статус (свободен, занят, обслуживание) |
| description | String? | Описание (необязательное поле) |

Все поля приватные, доступ через геттеры.

### Перечисления

**ComputerCategory** — категория компьютера:
- `gaming` — Игровой
- `office` — Офисный
- `vr` — VR

**ComputerStatus** — статус компьютера:
- `free` — Свободен
- `occupied` — Занят
- `maintenance` — Обслуживание

**ActionType** — тип действия для логирования:
- `start`, `add`, `delete`, `edit`, `search`, `list`, `stats`, `viewLogs`, `report`, `exit`, `error`

## Побайтовая спецификация формата data.bin

### Общая структура файла

Формат: `[4 bytes: int32 count] [record_1] [record_2] ... [record_N]`

### Формат данных одной записи (Computer)

| Смещение | Поле | Тип | Размер (байт) |
|----------|------|-----|---------------|
| 0 | id | int32 (big-endian) | 4 |
| 4 | name.length | int32 (big-endian) | 4 |
| 8 | name | UTF-8 string | name.length |
| 8 + name.length | pricePerHour | float64 (big-endian) | 8 |
| 16 + name.length | isAvailable | bool (0x00/0x01) | 1 |
| 17 + name.length | category | enum (byte) | 1 |
| 18 + name.length | status | enum (byte) | 1 |
| 19 + name.length | description | nullable string | var |

### Кодировка полей

- **int32**: 4 байта, big-endian
- **float64**: 8 байт, IEEE 754, big-endian
- **bool**: 1 байт (0x00 = false, 0x01 = true)
- **enum**: 1 байт (ordinal index)
- **String**: 4 байта длина (int32) + N байт данных (UTF-8)
- **nullable**: 1 байт флаг (0x00 = null, 0x01 = присутствует) + данные (если присутствует)

### Пример шестнадцатеричного дампа

Запись Computer(id=1, name="ПК-1", pricePerHour=150.0, isAvailable=true,
category=gaming, status=free, description=null):

```
00 00 00 01                    # id = 1
00 00 00 04                    # name.length = 4
D0 9F D0 9A 2D 31             # name = "ПК-1" (UTF-8)
40 62 80 00 00 00 00 00       # pricePerHour = 150.0 (float64, big-endian)
01                              # isAvailable = true
00                              # category = gaming (index 0)
00                              # status = free (index 0)
00                              # description = null (флаг 0x00)
```

## Структура проекта

```
computer_club/
├── bin/
│   └── main.dart                # Точка входа
├── lib/
│   ├── models/
│   │   ├── identifiable.dart     # Абстрактный класс Identifiable
│   │   ├── computer.dart         # Сущность Computer (приватные поля, геттеры)
│   │   └── enums.dart            # Перечисления (ComputerCategory, ComputerStatus, ActionType)
│   ├── repository/
│   │   └── repository.dart       # Хранилище Repository<T> (Map<int, T>, CRUD)
│   ├── storage/
│   │   └── binary_storage.dart   # Бинарная сериализация (ручная, big-endian)
│   ├── services/
│   │   ├── computer_service.dart # Сервисный слой (Menu → Service → Repository)
│   │   └── logger_service.dart   # Логирование через изолят
│   ├── menu/
│   │   └── menu.dart             # Пользовательский интерфейс (цикл, ввод, вызов сервисов)
│   └── exceptions/
│       └── exceptions.dart       # Исключения (Validation, NotFound, Storage, LogFile)
├── data.bin                      # Бинарный файл коллекции (создаётся при запуске)
├── logs.txt                      # Файл логов (создаётся при запуске)
├── logs_backup.txt               # Копия лога (openRead/openWrite, при генерации отчёта)
├── pubspec.yaml
└── README.md
```

## Схема взаимодействия компонентов

```
Menu → ComputerService (синхронно, вызов методов)
ComputerService → Repository (синхронно, CRUD операции)
ComputerService → BinaryStorage (асинхронно, save/load)
Menu → LoggerService (асинхронно, log())
LoggerService → Isolate (асинхронно, SendPort.send())
Isolate → logs.txt (асинхронно, запись)
```

## Инструкция по сборке и запуску

### Требования

- Dart SDK 3.0.0+ (null-safety)
- Windows 10+, macOS 12+, Ubuntu 20.04+

### Запуск

```bash
dart run bin/main.dart
```

### Компиляция

```bash
dart compile exe bin/main.dart -o app
./app
```

## Функциональность

1. Добавить компьютер
2. Удалить компьютер (по ID)
3. Редактировать компьютер
4. Поиск компьютеров
5. Показать все (с сортировкой по названию)
6. Статистика
7. Показать логи (чтение через RandomAccessFile)
8. Асинхронный отчёт (изолят + копирование лога через openRead/openWrite)
0. Выход

При первом запуске файл data.bin отсутствует — перехватывается исключение,
создаётся пустая коллекция, в лог пишется событие.
Коллекция заполняется 5 тестовыми объектами.
Все действия логируются в logs.txt через отдельный изолят.
