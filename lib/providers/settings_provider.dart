import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  String _forwardCmd = 'FORWARD';
  String _backwardCmd = 'BACKWARD';
  String _leftCmd = 'LEFT';
  String _rightCmd = 'RIGHT';
  String _stopCmd = 'STOP';
  double _obstacleThreshold = 30.0;

  String get forwardCmd => _forwardCmd;
  String get backwardCmd => _backwardCmd;
  String get leftCmd => _leftCmd;
  String get rightCmd => _rightCmd;
  String get stopCmd => _stopCmd;
  double get obstacleThreshold => _obstacleThreshold;

  SettingsProvider() {
    loadSettings();
  }

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _forwardCmd = prefs.getString('cmd_forward') ?? 'FORWARD';
    _backwardCmd = prefs.getString('cmd_backward') ?? 'BACKWARD';
    _leftCmd = prefs.getString('cmd_left') ?? 'LEFT';
    _rightCmd = prefs.getString('cmd_right') ?? 'RIGHT';
    _stopCmd = prefs.getString('cmd_stop') ?? 'STOP';
    _obstacleThreshold = prefs.getDouble('obstacle_threshold') ?? 30.0;
    notifyListeners();
  }

  Future<void> setCommand(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
    switch (key) {
      case 'cmd_forward': _forwardCmd = value; break;
      case 'cmd_backward': _backwardCmd = value; break;
      case 'cmd_left': _leftCmd = value; break;
      case 'cmd_right': _rightCmd = value; break;
      case 'cmd_stop': _stopCmd = value; break;
    }
    notifyListeners();
  }

  Future<void> setObstacleThreshold(double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('obstacle_threshold', value);
    _obstacleThreshold = value;
    notifyListeners();
  }
}
