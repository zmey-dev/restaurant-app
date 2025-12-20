enum CardType {
  visa,
  mastercard,
  amex,
  other,
}

class PaymentCard {
  final String id;
  final String cardNumber; // Last 4 digits for display
  final String? fullCardNumber; // Full card number for payment processing
  final String holderName;
  final String expiryDate; // MM/YY format
  final CardType type;
  final bool isDefault;

  PaymentCard({
    required this.id,
    required this.cardNumber,
    this.fullCardNumber,
    required this.holderName,
    required this.expiryDate,
    required this.type,
    this.isDefault = false,
  });

  String get maskedNumber {
    return '•••• •••• •••• $cardNumber';
  }

  String get iconPath {
    switch (type) {
      case CardType.visa:
        return 'assets/map/4.png'; // Visa icon
      case CardType.mastercard:
        return 'assets/map/3.png'; // Mastercard icon
      case CardType.amex:
        return 'assets/map/3.png'; // Amex icon
      case CardType.other:
        return 'assets/map/3.png'; // Generic card icon
    }
  }

  factory PaymentCard.fromJson(Map<String, dynamic> json) {
    return PaymentCard(
      id: json['id'],
      cardNumber: json['cardNumber'],
      fullCardNumber: json['fullCardNumber'],
      holderName: json['holderName'],
      expiryDate: json['expiryDate'],
      type: CardType.values.firstWhere(
        (e) => e.toString() == 'CardType.${json['type']}',
        orElse: () => CardType.other,
      ),
      isDefault: json['isDefault'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cardNumber': cardNumber,
      'fullCardNumber': fullCardNumber,
      'holderName': holderName,
      'expiryDate': expiryDate,
      'type': type.toString().split('.').last,
      'isDefault': isDefault,
    };
  }

  // Default cards for demo
  static List<PaymentCard> getDefaultCards() {
    return [
      PaymentCard(
        id: '1',
        cardNumber: '8709',
        holderName: 'Katherinne Molina',
        expiryDate: '09/27',
        type: CardType.mastercard,
        isDefault: false,
      ),
      PaymentCard(
        id: '2',
        cardNumber: '8709',
        holderName: 'Katherinne Molina',
        expiryDate: '09/27',
        type: CardType.visa,
        isDefault: true,
      ),
    ];
  }
}
