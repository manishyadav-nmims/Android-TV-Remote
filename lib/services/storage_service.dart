import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/tv_device.dart';

class StorageService {
  static const String _savedDevicesKey = 'saved_devices';
  static const String _lastConnectedKey = 'last_connected_device';

  Future<List<TvDevice>> getSavedDevices() async {
    final prefs = await SharedPreferences.getInstance();
    final devicesJson = prefs.getString(_savedDevicesKey);

    if (devicesJson == null) return [];

    final List<dynamic> decoded = json.decode(devicesJson);
    return decoded.map((json) => TvDevice.fromJson(json)).toList();
  }

  Future<void> saveDevice(TvDevice device) async {
    final prefs = await SharedPreferences.getInstance();
    final devices = await getSavedDevices();

    devices.removeWhere((d) => d.ip == device.ip && d.port == device.port);
    devices.insert(0, device);

    final encoded = json.encode(devices.map((d) => d.toJson()).toList());
    await prefs.setString(_savedDevicesKey, encoded);
  }

  Future<void> removeDevice(TvDevice device) async {
    final prefs = await SharedPreferences.getInstance();
    final devices = await getSavedDevices();

    devices.removeWhere((d) => d.ip == device.ip && d.port == device.port);

    final encoded = json.encode(devices.map((d) => d.toJson()).toList());
    await prefs.setString(_savedDevicesKey, encoded);
  }

  Future<TvDevice?> getLastConnectedDevice() async {
    final prefs = await SharedPreferences.getInstance();
    final deviceJson = prefs.getString(_lastConnectedKey);

    if (deviceJson == null) return null;

    return TvDevice.fromJson(json.decode(deviceJson));
  }

  Future<void> saveLastConnectedDevice(TvDevice device) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastConnectedKey, json.encode(device.toJson()));
  }

  Future<void> clearLastConnectedDevice() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_lastConnectedKey);
  }
}
