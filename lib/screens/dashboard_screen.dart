import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/robot_provider.dart';
import '../providers/settings_provider.dart';
import '../services/audio_service.dart';
import '../services/socket_service.dart';
import '../widgets/battery_widget.dart';
import '../widgets/camera_placeholder.dart';
import '../widgets/connection_status.dart';
import '../widgets/directional_controls.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late SocketService _socketService;

  @override
  void initState() {
    super.initState();
    _socketService = SocketService();
    _socketService.connect();
    _socketService.alertStream.listen(_onAlertReceived);
  }

  void _onAlertReceived(AlertData alert) {
    AudioService().playAlertSound();
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          backgroundColor: Colors.red.shade900,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.yellow),
              SizedBox(width: 8),
              Text(
                'Warning!',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Diseased Plant Detected!',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
              const SizedBox(height: 12),
              Text(
                'Disease: \${alert.disease}',
                style: const TextStyle(color: Colors.white70),
              ),
              Text(
                'Confidence: \${(alert.confidence * 100).toStringAsFixed(1)}%',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 12),
              if (alert.base64Image.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.memory(
                    base64Decode(alert.base64Image),
                    height: 150,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('DISMISS', style: TextStyle(color: Colors.white)),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const HistoryScreen()),
                );
              },
              child: const Text('VIEW HISTORY', style: TextStyle(color: Colors.yellow)),
            ),
          ],
        ),
      );
    }
  }

  @override
  void dispose() {
    _socketService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _socketService,
      child: Scaffold(
        backgroundColor: const Color(0xFF121212),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1E1E1E),
          elevation: 0,
          title: const Text(
            'Agri Robot Control',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.history, color: Colors.white),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const HistoryScreen()),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.settings, color: Colors.white),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const ConnectionStatus(),
                  const BatteryWidget(),
                ],
              ),
              const SizedBox(height: 24),
              const CameraPlaceholder(),
              const SizedBox(height: 24),
              Consumer<RobotProvider>(
                builder: (context, robot, _) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Mode: \${robot.isAutoMode ? "AUTO" : "MANUAL"}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Switch(
                          value: robot.isAutoMode,
                          activeColor: Colors.green,
                          inactiveThumbColor: Colors.blue,
                          onChanged: (value) {
                            robot.setMode(value);
                            _socketService.sendCommand(
                              value ? 'SET_AUTO' : 'SET_MANUAL',
                            );
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              Consumer<RobotProvider>(
                builder: (context, robot, _) {
                  return AnimatedOpacity(
                    opacity: robot.isAutoMode ? 0.0 : 1.0,
                    duration: const Duration(milliseconds: 300),
                    child: robot.isAutoMode
                        ? const SizedBox.shrink()
                        : Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E1E1E),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const DirectionalControls(),
                          ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
