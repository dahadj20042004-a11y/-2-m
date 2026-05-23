import 'package:flutter/foundation.dart';

class RobotProvider extends ChangeNotifier {
  bool _isAutoMode = false;

  bool get isAutoMode => _isAutoMode;

  void setMode(bool auto) {
    _isAutoMode = auto;
    notifyListeners();
  }
}
