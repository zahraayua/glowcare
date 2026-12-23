/// Hasil satu kali analisis kulit.
class AnalysisRecord {
  final DateTime date;
  final String skinType; // kunci: kering, normal, berminyak, kombinasi, sensitif
  final String concern; // kunci: jerawat, kusam, penuaan, flek, dehidrasi, none

  const AnalysisRecord({
    required this.date,
    required this.skinType,
    required this.concern,
  });

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'skinType': skinType,
        'concern': concern,
      };

  factory AnalysisRecord.fromJson(Map<String, dynamic> json) => AnalysisRecord(
        date: DateTime.parse(json['date'] as String),
        skinType: json['skinType'] as String,
        concern: json['concern'] as String,
      );
}

/// Janji konsultasi dengan dokter.
class Booking {
  final String id;
  final String doctor;
  final String specialty;
  final DateTime date;
  final String time; // format HH:mm
  final String mode; // Chat / Video Call
  final String complaint;
  final int fee;

  const Booking({
    required this.id,
    required this.doctor,
    required this.specialty,
    required this.date,
    required this.time,
    required this.mode,
    required this.complaint,
    required this.fee,
  });

  DateTime get dateTime {
    final parts = time.split(':');
    return DateTime(
      date.year,
      date.month,
      date.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'doctor': doctor,
        'specialty': specialty,
        'date': date.toIso8601String(),
        'time': time,
        'mode': mode,
        'complaint': complaint,
        'fee': fee,
      };

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
        id: json['id'] as String,
        doctor: json['doctor'] as String,
        specialty: json['specialty'] as String,
        date: DateTime.parse(json['date'] as String),
        time: json['time'] as String,
        mode: json['mode'] as String,
        complaint: json['complaint'] as String,
        fee: json['fee'] as int,
      );
}
