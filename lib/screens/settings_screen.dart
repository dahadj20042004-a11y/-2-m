import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../services/socket_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final socket = context.read<SocketService>();

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        title: const Text(
          'Robot Configuration',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Direction Commands'),
            const SizedBox(height: 12),
            _buildCommandField('Forward Command', settings.forwardCmd, 'cmd_forward', settings),
            _buildCommandField('Backward Command', settings.backwardCmd, 'cmd_backward', settings),
            _buildCommandField('Left Command', settings.leftCmd, 'cmd_left', settings),
            _buildCommandField('Right Command', settings.rightCmd, 'cmd_right', settings),
            _buildCommandField('Stop Command', settings.stopCmd, 'cmd_stop', settings),
            const SizedBox(height: 24),
            _buildSectionTitle('Obstacle Detection'),
            const SizedBox(height: 12),
            _buildThresholdField(settings, socket),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.green,
        fontSize: 18,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildCommandField(String label, String value, String key, SettingsProvider settings) {
    final controller = TextEditingController(text: value);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          filled: true,
          fillColor: const Color(0xFF1E1E1E),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.green, width: 2),
          ),
          suffixIcon: IconButton(
            icon: const Icon(Icons.save, color: Colors.green),
            onPressed: () {
              settings.setCommand(key, controller.text);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Command saved'),
                  backgroundColor: Colors.green,
                  duration: Duration(seconds: 1),
                ),
              );
            },
          ),
        ),
        onSubmitted: (text) => settings.setCommand(key, text),
      ),
    );
  }

  Widget _buildThresholdField(SettingsProvider settings, SocketService socket) {
    final controller = TextEditingController(text: settings.obstacleThreshold.toStringAsFixed(1));

    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: 'Obstacle Distance Threshold (cm)',
        labelStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: const Color(0xFF1E1E1E),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.green, width: 2),
        ),
        suffixIcon: IconButton(
          icon: const Icon(Icons.send, color: Colors.green),
          onPressed: () {
            final value = double.tryParse(controller.text);
            if (value != null) {
              settings.setObstacleThreshold(value);
              socket.sendCommand('SET_DIST|\${value.toStringAsFixed(1)}');
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Threshold set to \${value.toStringAsFixed(1)} cm and sent to robot'),
                  backgroundColor: Colors.green,
                  duration: const Duration(seconds: 2),
                ),
              );
            }
          },
        ),
      ),
      onSubmitted: (text) {
        final value = double.tryParse(text);
        if (value != null) {
          settings.setObstacleThreshold(value);
          socket.sendCommand('SET_DIST|\${value.toStringAsFixed(1)}');
        }
      },
    );
  }
}
