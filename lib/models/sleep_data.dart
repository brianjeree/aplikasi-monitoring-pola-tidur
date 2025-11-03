class SleepData {
  final int? id;
  final String sleepTime;
  final String wakeTime;
  final String duration;

  SleepData({
    this.id,
    required this.sleepTime,
    required this.wakeTime,
    required this.duration,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sleepTime': sleepTime,
      'wakeTime': wakeTime,
      'duration': duration,
    };
  }

  factory SleepData.fromMap(Map<String, dynamic> map) {
    return SleepData(
      id: map['id'],
      sleepTime: map['sleepTime'],
      wakeTime: map['wakeTime'],
      duration: map['duration'],
    );
  }
}
