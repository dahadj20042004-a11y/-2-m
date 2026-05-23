import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../services/socket_service.dart';

class DirectionalControls extends StatelessWidget {
  const DirectionalControls({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final socket = context.read<SocketService>();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildButton(Icons.arrow_upward, settings.forwardCmd, socket),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildButton(Icons.arrow_back, settings.leftCmd, socket),
            const SizedBox(width: 24),
            _buildStopButton(socket, settings.stopCmd),
            const SizedBox(width: 24),
            _buildButton(Icons.arrow_forward, settings.rightCmd, socket),
          ],
        ),
        const SizedBox(height: 12),
        _buildButton(Icons.arrow_downward, settings.backwardCmd, socket),
      ],
    );
  }

  Widget _buildButton(IconData icon, String command, SocketService socket) {
    return GestureDetector(
      onTapDown: (_) => socket.sendCommand(command),
      onTapUp: (_) => socket.sendCommand('STOP'),
      onTapCancel: () => socket.sendCommand('STOP'),
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          color: Colors.blueGrey.shade800,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 32),
      ),
    );
  }

  Widget _buildStopButton(SocketService socket, String stopCmd) {
    return GestureDetector(
      onTap: () => socket.sendCommand(stopCmd),
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: Colors.red.shade700,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.red.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(Icons.stop, color: Colors.white, size: 36),
      ),
    );
  }
}
