import 'package:equatable/equatable.dart';

/// Bookable time slot returned by `GET /services/{id}/slots?date=`.
class TimeSlotModel extends Equatable {
  const TimeSlotModel({
    required this.id,
    required this.startTime,
    required this.endTime,
    required this.isAvailable,
  });

  final String id;
  final String startTime;
  final String endTime;
  final bool isAvailable;

  String get label => '$startTime - $endTime';

  factory TimeSlotModel.fromJson(Map<String, dynamic> json) {
    return TimeSlotModel(
      id: json['id'] as String? ?? '',
      startTime: json['start_time'] as String? ?? '',
      endTime: json['end_time'] as String? ?? '',
      isAvailable: json['is_available'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'start_time': startTime,
    'end_time': endTime,
    'is_available': isAvailable,
  };

  @override
  List<Object?> get props => [id, startTime, endTime, isAvailable];
}
