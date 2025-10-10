class RentalOrder {
  final String id;
  final String userId;
  final String childName;
  final String phone;
  final List<String> toyIds;
  final String status;
  final DateTime createdAt;
  final DateTime? pickupDate;
  final bool notifyWhenAvailable;

  RentalOrder({
    required this.id,
    required this.userId,
    required this.childName,
    required this.phone,
    required this.toyIds,
    required this.status,
    required this.createdAt,
    this.pickupDate,
    this.notifyWhenAvailable = false,
  });

  factory RentalOrder.fromMap(String id, Map<String, dynamic> data) {
    return RentalOrder(
      id: id,
      userId: data['user_id'] ?? data['userId'] ?? '',
      childName: data['child_name'] ?? data['childName'] ?? '',
      phone: data['phone'] ?? data['email'] ?? '',
      toyIds: List<String>.from(data['toy_ids'] ?? data['toyIds'] ?? []),
      status: data['status'] ?? 'pending',
      createdAt: data['created_at'] != null 
          ? DateTime.parse(data['created_at'].toString())
          : (data['createdAt'] != null 
              ? DateTime.parse(data['createdAt'].toString())
              : DateTime.now()),
      pickupDate: data['pickup_date'] != null
          ? DateTime.parse(data['pickup_date'].toString())
          : (data['pickupDate'] != null
              ? DateTime.parse(data['pickupDate'].toString())
              : null),
      notifyWhenAvailable: data['notify_when_available'] ?? 
                          data['notifyWhenAvailable'] ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
        'user_id': userId,
        'child_name': childName,
        'phone': phone,
        'toy_ids': toyIds,
        'status': status,
        'created_at': createdAt.toIso8601String(),
        'pickup_date': pickupDate?.toIso8601String(),
        'notify_when_available': notifyWhenAvailable,
      };
}
