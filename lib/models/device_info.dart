import 'package:equatable/equatable.dart';

class DeviceInfo extends Equatable {
  const DeviceInfo({
    required this.id,
    required this.name,
    required this.project,
    required this.online,
    required this.lastOnline,
    this.firmware = '1.2.0',
    this.batteryPercent = 86,
    this.signalBars = 3,
    this.lastPayload,
  });

  final String id;
  final String name;
  final String project;
  final bool online;
  final DateTime lastOnline;
  final String firmware;
  final int batteryPercent;
  final int signalBars;
  final Map<String, dynamic>? lastPayload;

  DeviceInfo copyWith({
    bool? online,
    DateTime? lastOnline,
    Map<String, dynamic>? lastPayload,
    int? signalBars,
  }) {
    return DeviceInfo(
      id: id,
      name: name,
      project: project,
      online: online ?? this.online,
      lastOnline: lastOnline ?? this.lastOnline,
      firmware: firmware,
      batteryPercent: batteryPercent,
      signalBars: signalBars ?? this.signalBars,
      lastPayload: lastPayload ?? this.lastPayload,
    );
  }

  @override
  List<Object?> get props => [id, name, project, online, lastOnline];
}
