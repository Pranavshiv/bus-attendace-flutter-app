class Student {
  final int id;
  final String name;
  final String rollNo;
  final int stopId;

  Student({required this.id, required this.name, required this.rollNo, required this.stopId});

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'],
      name: json['name'],
      rollNo: json['roll_no'],
      stopId: json['stop_id'],
    );
  }
}