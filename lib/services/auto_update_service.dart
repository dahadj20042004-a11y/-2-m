import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AutoUpdateService {
  static final AutoUpdateService _instance = AutoUpdateService._internal();
  factory AutoUpdateService() => _instance;
  AutoUpdateService._internal();

  Timer? _timer;
  final String _configUrl = 'https://your-site.com/api/robot-config';

  void startAutoSync() {
    _timer?.cancel();
    _fetchConfig();
    _timer = Timer.periodic(const Duration(minutes: 5), (_) => _fetchConfig());
  }

  Future<void> _fetchConfig() async {
    try {
      final response = await http.get(
        Uri.parse(_configUrl),
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final config = jsonDecode(response.body);
        await _applyConfig(config);
      }
    } catch (e) {
      print('Auto-sync failed: $e');
    }
  }

  Future<void> _applyConfig(Map<String, dynamic> config) async {
    final prefs = await SharedPreferences.getInstance();
    if (config['forward_cmd'] != null) {
      await prefs.setString('cmd_forward', config['forward_cmd']);
    }
    if (config['backward_cmd'] != null) {
      await prefs.setString('cmd_backward', config['backward_cmd']);
    }
    if (config['left_cmd'] != null) {
      await prefs.setString('cmd_left', config['left_cmd']);
    }
    if (config['right_cmd'] != null) {
      await prefs.setString('cmd_right', config['right_cmd']);
    }
    if (config['stop_cmd'] != null) {
      await prefs.setString('cmd_stop', config['stop_cmd']);
    }
    if (config['obstacle_threshold'] != null) {
      await prefs.setDouble('obstacle_threshold', config['obstacle_threshold'].toDouble());
    }
  }

  void stopAutoSync() {
    _timer?.cancel();
    _timer = null;
  }
}
