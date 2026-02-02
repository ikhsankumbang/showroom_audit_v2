class AuditSession {
  final DateTime auditTime;
  final double score;
  
  // --- DATA LOKASI ---
  final double latitude;  // Contoh: -6.200000
  final double longitude; // Contoh: 106.816666
  final String address;   // Contoh: "Showroom Honda, Jl. Gatot Subroto..."
  
  // Checklist data can be added here later
  final Map<String, bool> checklist;

  AuditSession({
    required this.auditTime,
    required this.score,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.checklist,
  });

  // Factory constructor to create a session from JSON (if needed later)
  factory AuditSession.fromJson(Map<String, dynamic> json) {
    return AuditSession(
      auditTime: DateTime.parse(json['auditTime']),
      score: json['score'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      address: json['address'],
      checklist: Map<String, bool>.from(json['checklist'] ?? {}),
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'auditTime': auditTime.toIso8601String(),
      'score': score,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'checklist': checklist,
    };
  }
}
