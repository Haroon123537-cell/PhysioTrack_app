class ConnectionRequest {
  final String id;
  final String patientId;
  final String physiotherapistId;
  final String condition;
  final String description;
  final String status;
  final DateTime createdAt;
  final DateTime? acceptedAt;

  const ConnectionRequest({
    required this.id,
    required this.patientId,
    required this.physiotherapistId,
    required this.condition,
    required this.description,
    required this.status,
    required this.createdAt,
    this.acceptedAt,
  });
}
