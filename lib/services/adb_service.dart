import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import '../models/tv_device.dart';

class AdbService {
  Socket? _socket;
  final StreamController<String> _messageController = StreamController<String>.broadcast();
  bool _isConnected = false;

  Stream<String> get messages => _messageController.stream;
  bool get isConnected => _isConnected;

  Future<bool> connect(TvDevice device) async {
    try {
      _socket = await Socket.connect(device.ip, device.port, timeout: const Duration(seconds: 5));
      _isConnected = true;

      _socket!.listen(
            (data) {
          final message = utf8.decode(data);
          _messageController.add(message);
        },
        onDone: () {
          _isConnected = false;
          _messageController.add('Connection closed');
        },
        onError: (error) {
          _isConnected = false;
          _messageController.addError(error);
        },
      );

      await _sendAdbConnect();
      return true;
    } catch (e) {
      _isConnected = false;
      return false;
    }
  }

  Future<void> _sendAdbConnect() async {
    if (_socket == null) return;

    final connectMessage = 'host:transport-any';
    final messageBytes = utf8.encode(connectMessage);
    final length = messageBytes.length.toRadixString(16).padLeft(4, '0');
    final fullMessage = utf8.encode(length) + messageBytes;

    _socket!.add(fullMessage);
    await _socket!.flush();
  }

  Future<void> sendKeyEvent(int keyCode) async {
    if (_socket == null || !_isConnected) {
      throw Exception('Not connected to TV');
    }

    try {
      final command = 'shell:input keyevent $keyCode';
      final commandBytes = utf8.encode(command);
      final length = commandBytes.length.toRadixString(16).padLeft(4, '0');
      final fullMessage = utf8.encode(length) + commandBytes;

      _socket!.add(fullMessage);
      await _socket!.flush();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> sendDpadUp() => sendKeyEvent(19);
  Future<void> sendDpadDown() => sendKeyEvent(20);
  Future<void> sendDpadLeft() => sendKeyEvent(21);
  Future<void> sendDpadRight() => sendKeyEvent(22);
  Future<void> sendDpadCenter() => sendKeyEvent(23);
  Future<void> sendBack() => sendKeyEvent(4);
  Future<void> sendHome() => sendKeyEvent(3);
  Future<void> sendVolumeUp() => sendKeyEvent(24);
  Future<void> sendVolumeDown() => sendKeyEvent(25);
  Future<void> sendVolumeMute() => sendKeyEvent(164);
  Future<void> sendPower() => sendKeyEvent(26);
  Future<void> sendMenu() => sendKeyEvent(82);
  Future<void> sendPlayPause() => sendKeyEvent(85);

  void disconnect() {
    _socket?.close();
    _socket = null;
    _isConnected = false;
  }

  void dispose() {
    disconnect();
    _messageController.close();
  }
}
