class Branch {
  final String id;
  final String name;
  final String address;
  final String address2;
  final double latitude;
  final double longitude;
  final String openTime; // Format: "HH:mm"
  final String closeTime; // Format: "HH:mm"
  final List<int> operatingDays; // 1-7 (Monday-Sunday)
  final String iconSelected; // Asset path for selected state (white logo)
  final String iconUnselected; // Asset path for unselected state (green logo)

  Branch({
    required this.id,
    required this.name,
    required this.address,
    required this.address2,
    required this.latitude,
    required this.longitude,
    required this.openTime,
    required this.closeTime,
    required this.operatingDays,
    required this.iconSelected,
    required this.iconUnselected,
  });

  bool isOpen() {
    final now = DateTime.now();
    final currentDay = now.weekday; // 1 = Monday, 7 = Sunday

    // Check if today is an operating day
    if (!operatingDays.contains(currentDay)) {
      return false;
    }

    // Parse opening and closing times
    final openParts = openTime.split(':');
    final closeParts = closeTime.split(':');

    final openDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(openParts[0]),
      int.parse(openParts[1]),
    );

    final closeDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(closeParts[0]),
      int.parse(closeParts[1]),
    );

    // Check if current time is between open and close
    return now.isAfter(openDateTime) && now.isBefore(closeDateTime);
  }

  factory Branch.fromJson(Map<String, dynamic> json) {
    return Branch(
      id: json['id'],
      name: json['name'],
      address: json['address'],
      address2: json['address2'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      openTime: json['openTime'],
      closeTime: json['closeTime'],
      operatingDays: List<int>.from(json['operatingDays']),
      iconSelected: json['iconSelected'],
      iconUnselected: json['iconUnselected'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'address2': address2,
      'latitude': latitude,
      'longitude': longitude,
      'openTime': openTime,
      'closeTime': closeTime,
      'operatingDays': operatingDays,
      'iconSelected': iconSelected,
      'iconUnselected': iconUnselected,
    };
  }

  // Default branches for demo
  static List<Branch> getDefaultBranches() {
    return [
      Branch(
        id: '1',
        name: 'San Miguel Centro',
        address: '9a Avenida Norte Barrio, San Francisco,',
        address2: 'Local 507 San Miguel, El Salvador',
        latitude: 13.48333,
        longitude: -88.18333,
        openTime: '08:00',
        closeTime: '22:00',
        operatingDays: [1, 2, 3, 4, 5, 6, 7], // All days
        iconSelected: 'assets/map/12.png',
        iconUnselected: 'assets/map/11.png',
      ),
      Branch(
        id: '2',
        name: 'San Miguel Plaza Mónaco',
        address: 'Centro Comercial Plaza Mónaco.',
        address2: 'Local B6. San Miguel El Salvador',
        latitude: 13.47500,
        longitude: -88.17000,
        openTime: '09:00',
        closeTime: '21:00',
        operatingDays: [1, 2, 3, 4, 5, 6, 7], // All days
        iconSelected: 'assets/map/12.png',
        iconUnselected: 'assets/map/11.png',
      ),
    ];
  }
}
