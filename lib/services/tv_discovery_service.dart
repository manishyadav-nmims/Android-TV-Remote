import 'dart:async';
import 'dart:io';
import 'package:bonsoir/bonsoir.dart';
import '../models/tv_device.dart';

class TvDiscoveryService {
  final List<TvDevice> _discoveredDevices = [];
  final StreamController<List<TvDevice>> _devicesController = StreamController<List<TvDevice>>.broadcast();
  BonsoirDiscovery? _discovery;
  StreamSubscription? _discoverySubscription;

  Stream<List<TvDevice>> get devicesStream => _devicesController.stream;
  List<TvDevice> get devices => List.unmodifiable(_discoveredDevices);

  Future<void> startDiscovery() async {
    _discoveredDevices.clear();

    _discovery = BonsoirDiscovery(type: '_adb-tls-connect._tcp');
    await _discovery!.initialize();

    _discoverySubscription = _discovery!.eventStream!.listen((event) {
      switch (event) {
        case BonsoirDiscoveryServiceFoundEvent():
          print('Service found: ${event.service.toJson()}');
          event.service.resolve(_discovery!.serviceResolver);
          break;

        case BonsoirDiscoveryServiceResolvedEvent():
          print('Service resolved: ${event.service.toJson()}');
          final service = event.service;

          // Get IP address from the resolved service
          final ip = service.host;

          if (service.name != null && ip != null) {
            final device = TvDevice(
              name: service.name!,
              ip: ip,
              port: service.port,
              id: '$ip:${service.port}',
            );

            if (!_discoveredDevices.contains(device)) {
              _discoveredDevices.add(device);
              _devicesController.add(List.from(_discoveredDevices));
            }
          }
          break;

        case BonsoirDiscoveryServiceLostEvent():
          print('Service lost: ${event.service.toJson()}');
          // Optionally remove the device from the list
          final service = event.service;
          final ip = service.host;
          if (ip != null) {
            _discoveredDevices.removeWhere((device) => device.ip == ip);
            _devicesController.add(List.from(_discoveredDevices));
          }
          break;

        case BonsoirDiscoveryServiceUpdatedEvent():
          print('Service updated: ${event.service.toJson()}');
          break;

        default:
          print('Another event occurred: $event');
          break;
      }
    });

    await _discovery!.start();

    await Future.delayed(const Duration(seconds: 2));
    await scanLocalNetwork();
  }

  Future<void> scanLocalNetwork() async {
    try {
      final interfaces = await NetworkInterface.list();
      for (var interface in interfaces) {
        for (var addr in interface.addresses) {
          if (addr.type == InternetAddressType.IPv4 && !addr.isLoopback) {
            final subnet = addr.address.substring(0, addr.address.lastIndexOf('.'));
            await _scanSubnet(subnet);
          }
        }
      }
    } catch (e) {
      print('Error scanning network: $e');
    }
  }

  Future<void> _scanSubnet(String subnet) async {
    final List<Future<void>> scanTasks = [];

    for (int i = 1; i < 255; i++) {
      final ip = '$subnet.$i';
      scanTasks.add(_checkDevice(ip));
    }

    await Future.wait(scanTasks);
  }

  Future<void> _checkDevice(String ip) async {
    try {
      final socket = await Socket.connect(ip, 5555, timeout: const Duration(milliseconds: 500));
      socket.destroy();

      final device = TvDevice(
        name: 'Android TV ($ip)',
        ip: ip,
        port: 5555,
        id: '$ip:5555',
      );

      if (!_discoveredDevices.contains(device)) {
        _discoveredDevices.add(device);
        _devicesController.add(List.from(_discoveredDevices));
      }
    } catch (e) {
      // Silently ignore connection failures
    }
  }

  Future<void> stopDiscovery() async {
    await _discoverySubscription?.cancel();
    await _discovery?.stop();
    _discovery = null;
  }

  void dispose() {
    stopDiscovery();
    _devicesController.close();
  }
}