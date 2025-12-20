enum AddressType {
  home,
  work,
  other,
}

class Address {
  final String id;
  final String title;
  final AddressType type;
  final String street;
  final double latitude;
  final double longitude;

  Address({
    required this.id,
    required this.title,
    required this.type,
    required this.street,
    required this.latitude,
    required this.longitude,
  });

  String get iconPath {
    switch (type) {
      case AddressType.home:
        return 'assets/map/2.png'; // Home icon
      case AddressType.work:
        return 'assets/map/1.png'; // Work/office icon
      case AddressType.other:
        return 'assets/map/44.png'; // Location pin icon
    }
  }

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: json['id'],
      title: json['title'],
      type: AddressType.values.firstWhere(
        (e) => e.toString() == 'AddressType.${json['type']}',
        orElse: () => AddressType.other,
      ),
      street: json['street'],
      latitude: json['latitude'],
      longitude: json['longitude'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'type': type.toString().split('.').last,
      'street': street,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  // Default addresses for demo
  static List<Address> getDefaultAddresses() {
    return [
      Address(
        id: '1',
        title: 'Casa',
        type: AddressType.home,
        street: 'Calle Los Almendros, Colonia Jardines',
        latitude: 13.69294,
        longitude: -89.21819,
      ),
      Address(
        id: '2',
        title: 'Oficina',
        type: AddressType.work,
        street: 'Calle Los Almendros, Colonia Jardines',
        latitude: 13.69294,
        longitude: -89.21819,
      ),
    ];
  }
}
