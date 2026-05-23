import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';

class SocketService extends ChangeNotifier {
  Socket? _socket;
  bool _isConnected = false;
  String _batteryLevel = "0";
  final StreamController<AlertData> _alertController = StreamController<AlertData>.broadcast();

  bool get isConnected => _isConnected;
  String get batteryLevel => _batteryLevel;
  Stream<AlertData> get alertStream => _alertController.stream;

  Future<void> connect() async {
    if (_isConnected) return;
    try {
      _socket = await Socket.connect('192.168.4.1', 5000, timeout: const Duration(seconds: 5));
      _isConnected = true;
      notifyListeners();

      _socket!.listen(
        _onData,
        onDone: _onDisconnected,
        onError: _onError,
        cancelOnError: false,
      );
    } catch (e) {
      _isConnected = false;
      notifyListeners();
      debugPrint('Socket connection error: $e');
    }
  }

  void _onData(Uint8List data) {
    final raw = utf8.decode(data);
    final lines = raw.split('\n').where((l) => l.trim().isNotEmpty);

    for (final line in lines) {
      if (line.startsWith('BATT|')) {
        _batteryLevel = line.split('|')[1];
        notifyListeners();
      } else if (line.startsWith('ALERT|')) {
        final parts = line.split('|');
        if (parts.length >= 4) {
          _alertController.add(AlertData(
            disease: parts[1],
            confidence: double.tryParse(parts[2]) ?? 0.0,
            base64Image: parts[3],
          ));
        }
      }
    }
  }

  void _onDisconnected() {
    _isConnected = false;
    _socket = null;
    notifyListeners();
  }

  void _onError(error) {
    debugPrint('Socket error: $error');
    _onDisconnected();
  }

  void sendCommand(String command) {
    if (_socket != null && _isConnected) {
      _socket!.write('$command\n');
      _socket!.flush();
    }
  }

  void disconnect() {
    _socket?.close();
    _socket = null;
    _isConnected = false;
    notifyListeners();
  }

  @override
  void dispose() {
    disconnect();
    _alertController.close();
    super.dispose();
  }
}

class AlertData {
  final String disease;
  final double confidence;
  final String base64Image;

  AlertData({
    required this.disease,
    required this.confidence,
    required this.base64Image,
  });
}
