class ApplicationModel {
  final String id;
  final String workerId;
  final String publicationId;
  final String appliedAt;

  ApplicationModel({
    required this.id,
    required this.workerId,
    required this.publicationId,
    required this.appliedAt,
  });

  factory ApplicationModel.fromJson(Map<String, dynamic> json) =>
      ApplicationModel(
        id: json['id'].toString(),
        workerId: json['worker']['id'].toString(),
        publicationId: json['publication']['id'].toString(),
        appliedAt: json['appliedAt'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'workerId': workerId,
        'publicationId': publicationId,
        'appliedAt': appliedAt,
      };
}
