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

  factory RentalOrder.fromMap(String id, Map<String, dynamic> data) => RentalOrder(
        id: id,
        userId: data['user_id'] ?? '', // snake_case from database
        childName: data['child_name'] ?? '', // snake_case from database
        phone: data['phone'] ?? '',
        toyIds: List<String>.from(data['toy_ids'] ?? []), // snake_case from database
        status: data['status'] ?? 'pending',
        createdAt: data['created_at'] != null // snake_case from database
            ? (data['created_at'] is DateTime 
                ? data['created_at'] 
                : DateTime.parse(data['created_at'])) 
            : DateTime.now(),
        pickupDate: data['pickup_date'] != null // snake_case from database
            ? (data['pickup_date'] is DateTime 
                ? data['pickup_date'] 
                : DateTime.parse(data['pickup_date']))
            : null,
        notifyWhenAvailable: data['notify_when_available'] ?? false, // snake_case from database
      );

  Map<String, dynamic> toMap() => {
        'user_id': userId, // snake_case for database
        'child_name': childName, // snake_case for database
        'phone': phone,
        'toy_ids': toyIds, // snake_case for database
        'status': status,
        'created_at': createdAt.toIso8601String(), // snake_case for database
        'pickup_date': pickupDate?.toIso8601String(), // snake_case for database
        'notify_when_available': notifyWhenAvailable, // snake_case for database
      };
}
