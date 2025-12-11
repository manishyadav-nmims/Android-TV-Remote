import 'package:flutter/material.dart';
import '../models/tv_device.dart';
import '../services/adb_service.dart';
import '../widgets/dPad_widget.dart';
import '../widgets/remote_button.dart';

class RemoteControlScreen extends StatefulWidget {
  final TvDevice device;

  const RemoteControlScreen({Key? key, required this.device}) : super(key: key);

  @override
  State<RemoteControlScreen> createState() => _RemoteControlScreenState();
}

class _RemoteControlScreenState extends State<RemoteControlScreen> {
  final AdbService _adbService = AdbService();
  bool _isConnecting = true;
  String _statusMessage = 'Connecting...';

  @override
  void initState() {
    super.initState();
    _connectToDevice();
  }

  Future<void> _connectToDevice() async {
    try {
      final connected = await _adbService.connect(widget.device);
      if (mounted) {
        setState(() {
          _isConnecting = false;
          _statusMessage = connected ? 'Connected' : 'Connection failed';
        });

        if (!connected) {
          _showError('Failed to connect to ${widget.device.name}');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isConnecting = false;
          _statusMessage = 'Error: $e';
        });
        _showError('Connection error: $e');
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red[700],
      ),
    );
  }

  Future<void> _sendCommand(Future<void> Function() command, String commandName) async {
    try {
      await command();
    } catch (e) {
      _showError('Failed to send $commandName command');
    }
  }

  @override
  void dispose() {
    _adbService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        title: Text(widget.device.name),
        backgroundColor: Colors.grey[850],
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              _adbService.isConnected ? Icons.wifi : Icons.wifi_off,
              color: _adbService.isConnected ? Colors.green : Colors.red,
            ),
            onPressed: _isConnecting ? null : _connectToDevice,
          ),
        ],
      ),
      body: _isConnecting
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              _statusMessage,
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            DPadWidget(
              onUp: () => _sendCommand(_adbService.sendDpadUp, 'Up'),
              onDown: () => _sendCommand(_adbService.sendDpadDown, 'Down'),
              onLeft: () => _sendCommand(_adbService.sendDpadLeft, 'Left'),
              onRight: () => _sendCommand(_adbService.sendDpadRight, 'Right'),
              onCenter: () => _sendCommand(_adbService.sendDpadCenter, 'OK'),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                RemoteButton(
                  icon: Icons.arrow_back,
                  label: 'Back',
                  onPressed: () => _sendCommand(_adbService.sendBack, 'Back'),
                ),
                RemoteButton(
                  icon: Icons.home,
                  label: 'Home',
                  onPressed: () => _sendCommand(_adbService.sendHome, 'Home'),
                  color: Colors.blue[700],
                ),
                RemoteButton(
                  icon: Icons.menu,
                  label: 'Menu',
                  onPressed: () => _sendCommand(_adbService.sendMenu, 'Menu'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Volume',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                RemoteButton(
                  icon: Icons.volume_down,
                  onPressed: () => _sendCommand(_adbService.sendVolumeDown, 'Volume Down'),
                  size: 70,
                ),
                RemoteButton(
                  icon: Icons.volume_mute,
                  onPressed: () => _sendCommand(_adbService.sendVolumeMute, 'Mute'),
                  size: 70,
                ),
                RemoteButton(
                  icon: Icons.volume_up,
                  onPressed: () => _sendCommand(_adbService.sendVolumeUp, 'Volume Up'),
                  size: 70,
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                RemoteButton(
                  icon: Icons.power_settings_new,
                  label: 'Power',
                  onPressed: () => _sendCommand(_adbService.sendPower, 'Power'),
                  color: Colors.red[700],
                ),
                RemoteButton(
                  icon: Icons.play_arrow,
                  label: 'Play',
                  onPressed: () => _sendCommand(_adbService.sendPlayPause, 'Play/Pause'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
