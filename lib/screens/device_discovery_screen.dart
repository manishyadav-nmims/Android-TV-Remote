import 'package:flutter/material.dart';
import '../models/tv_device.dart';
import '../services/tv_discovery_service.dart';
import '../services/storage_service.dart';
import 'remote_control_screen.dart';

class DeviceDiscoveryScreen extends StatefulWidget {
  const DeviceDiscoveryScreen({Key? key}) : super(key: key);

  @override
  State<DeviceDiscoveryScreen> createState() => _DeviceDiscoveryScreenState();
}

class _DeviceDiscoveryScreenState extends State<DeviceDiscoveryScreen> {
  final TvDiscoveryService _discoveryService = TvDiscoveryService();
  final StorageService _storageService = StorageService();
  List<TvDevice> _devices = [];
  List<TvDevice> _savedDevices = [];
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    _loadSavedDevices();
    _discoveryService.devicesStream.listen((devices) {
      if (mounted) {
        setState(() {
          _devices = devices;
        });
      }
    });
  }

  Future<void> _loadSavedDevices() async {
    final saved = await _storageService.getSavedDevices();
    if (mounted) {
      setState(() {
        _savedDevices = saved;
      });
    }
  }

  Future<void> _startScanning() async {
    setState(() {
      _isScanning = true;
      _devices = [];
    });

    try {
      await _discoveryService.startDiscovery();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error scanning: $e'),
            backgroundColor: Colors.red[700],
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isScanning = false;
        });
      }
    }
  }

  Future<void> _connectToDevice(TvDevice device) async {
    await _storageService.saveDevice(device);
    await _storageService.saveLastConnectedDevice(device);

    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => RemoteControlScreen(device: device),
        ),
      );
    }
  }

  Future<void> _removeDevice(TvDevice device) async {
    await _storageService.removeDevice(device);
    await _loadSavedDevices();
  }

  @override
  void dispose() {
    _discoveryService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        title: const Text('Android TV Remote'),
        backgroundColor: Colors.grey[850],
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ElevatedButton.icon(
                  onPressed: _isScanning ? null : _startScanning,
                  icon: _isScanning
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                      : const Icon(Icons.search),
                  label: Text(_isScanning ? 'Scanning...' : 'Scan for TVs'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[700],
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Make sure your TV has ADB over network enabled',
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          if (_savedDevices.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'Saved Devices',
                style: TextStyle(
                  color: Colors.grey[300],
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _savedDevices.length,
              itemBuilder: (context, index) {
                final device = _savedDevices[index];
                return _buildDeviceCard(device, isSaved: true);
              },
            ),
          ],
          if (_devices.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'Available Devices',
                style: TextStyle(
                  color: Colors.grey[300],
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: _devices.length,
                itemBuilder: (context, index) {
                  final device = _devices[index];
                  return _buildDeviceCard(device);
                },
              ),
            ),
          ] else if (!_isScanning && _devices.isEmpty) ...[
            Expanded(
              child: Center(
                child: Text(
                  'No devices found.\nTap "Scan for TVs" to search.',
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDeviceCard(TvDevice device, {bool isSaved = false}) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.grey[850],
      child: ListTile(
        leading: Icon(
          Icons.tv,
          color: Colors.blue[400],
          size: 36,
        ),
        title: Text(
          device.name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          '${device.ip}:${device.port}',
          style: TextStyle(color: Colors.grey[400]),
        ),
        trailing: isSaved
            ? IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () => _removeDevice(device),
        )
            : const Icon(Icons.arrow_forward_ios, color: Colors.white70),
        onTap: () => _connectToDevice(device),
      ),
    );
  }
}
