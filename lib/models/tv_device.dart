class TvDevice {
  final String name;
  final String ip;
  final int port;
  final String? id;
  bool isConnected;

  TvDevice({
    required this.name,
    required this.ip,
    this.port = 5555,
    this.id,
    this.isConnected = false,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'ip': ip,
    'port': port,
    'id': id,
    'isConnected': isConnected,
  };

  factory TvDevice.fromJson(Map<String, dynamic> json) => TvDevice(
    name: json['name'] as String,
    ip: json['ip'] as String,
    port: json['port'] as int? ?? 5555,
    id: json['id'] as String?,
    isConnected: json['isConnected'] as bool? ?? false,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is TvDevice &&
              runtimeType == other.runtimeType &&
              ip == other.ip &&
              port == other.port;

  @override
  int get hashCode => ip.hashCode ^ port.hashCode;

  @override
  String toString() => 'TvDevice(name: $name, ip: $ip, port: $port)';
}
