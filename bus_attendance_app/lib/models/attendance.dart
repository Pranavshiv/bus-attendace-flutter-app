class Attendance {
  final int? id;
  final int studentId;
  final String? studentName;
  final String? rollNo;
  final String? date;
  final String? time;
  final String? status;
  final String? session;

  Attendance({
    this.id,
    required this.studentId,
    this.studentName,
    this.rollNo,
    this.date,
    this.time,
    this.status,
    this.session,
  });

  factory Attendance.fromJson(Map<String, dynamic> json) {
    print('Parsing Attendance JSON: $json');
    print('ID value: ${json['id']}, type: ${json['id'].runtimeType}');
    return Attendance(
      id: json['id'] != null ? (json['id'] is int ? json['id'] as int : int.parse(json['id'].toString())) : null,
      studentId: json['student_id'] as int,
      studentName: json['student_name'] as String? ?? json['name'] as String?,
      rollNo: json['roll_no'] as String?,
      date: json['date'] as String?,
      time: json['time'] as String?,
      status: json['status'] as String?,
      session: json['session'] as String?,
    );
  }
}