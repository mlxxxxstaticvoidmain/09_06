import 'dart:io';
import 'dart:isolate';

import '../exceptions/exceptions.dart';
import '../models/enums.dart';

class LoggerService {
  final String filePath;
  SendPort? _sendPort;
  Isolate? _isolate;

  LoggerService(this.filePath);

  Future<void> init() async {
    final receivePort = ReceivePort();
    _isolate = await Isolate.spawn(_logIsolateEntry, {
      'sendPort': receivePort.sendPort,
      'filePath': filePath,
    });
    _sendPort = await receivePort.first as SendPort;
  }

  void log(ActionType action, String message) {
    final timestamp = _getTimestamp();
    final logLine = '[$timestamp] [$action] $message';
    _sendPort?.send(logLine);
  }

  Future<List<String>> getLastLines(int n) async {
    final file = File(filePath);
    if (!await file.exists()) {
      return [];
    }

    try {
      final lines = <String>[];
      final raf = await file.open(mode: FileMode.read);

      try {
        final length = await raf.length();
        if (length == 0) return [];

        int pos = length;
        int newlineCount = 0;
        final buffer = <int>[];

        while (pos > 0 && newlineCount <= n) {
          pos--;
          await raf.setPosition(pos);
          final byte = await raf.readByte();

          if (byte == 0x0A) {
            newlineCount++;
            if (newlineCount > n) break;
            if (buffer.isNotEmpty) {
              lines.add(String.fromCharCodes(buffer.reversed));
              buffer.clear();
            }
          } else if (byte != 0x0D) {
            buffer.add(byte);
          }
        }

        if (buffer.isNotEmpty) {
          lines.add(String.fromCharCodes(buffer.reversed));
          buffer.clear();
        }

        return lines.reversed.toList();
      } finally {
        await raf.close();
      }
    } catch (e) {
      throw LogFileException('Ошибка чтения лога: $e');
    }
  }

  Future<void> copyLogTo(String destPath) async {
    final src = File(filePath);
    if (!await src.exists()) return;

    try {
      final dest = File(destPath);
      final reader = src.openRead();
      final writer = dest.openWrite();
      await reader.pipe(writer);
      await writer.flush();
      await writer.close();
    } catch (e) {
      throw LogFileException('Ошибка копирования лога: $e');
    }
  }

  void dispose() {
    _isolate?.kill();
  }

  static String _getTimestamp() {
    final now = DateTime.now();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    final h = now.hour.toString().padLeft(2, '0');
    final min = now.minute.toString().padLeft(2, '0');
    final s = now.second.toString().padLeft(2, '0');
    return '$y-$m-$d $h:$min:$s';
  }

  static void _logIsolateEntry(Map<String, dynamic> params) {
    final sendPort = params['sendPort'] as SendPort;
    final filePath = params['filePath'] as String;
    final receivePort = ReceivePort();

    sendPort.send(receivePort.sendPort);

    receivePort.listen((message) {
      if (message is String) {
        try {
          final file = File(filePath);
          file.writeAsStringSync(message + '\n', mode: FileMode.append);
        } catch (_) {
          stderr.writeln('Ошибка записи в лог-файл');
        }
      }
    });
  }
}
