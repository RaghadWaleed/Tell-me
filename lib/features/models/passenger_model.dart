class PassengerModel {
  final String id;
  final String nameAr;
  final String nameEn;
  final String seat;
  final String phone;
  final bool isBoarded;
  final DateTime? boardedAt;
  final bool checkedInByDriver;

  const PassengerModel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.seat,
    required this.phone,
    this.isBoarded = false,
    this.boardedAt,
    this.checkedInByDriver = false,
  });

  String getName(bool isArabic) => isArabic ? nameAr : nameEn;

  PassengerModel copyWith({
    String? id,
    String? nameAr,
    String? nameEn,
    String? seat,
    String? phone,
    bool? isBoarded,
    DateTime? boardedAt,
    bool clearBoardedAt = false,
    bool? checkedInByDriver,
  }) {
    return PassengerModel(
      id: id ?? this.id,
      nameAr: nameAr ?? this.nameAr,
      nameEn: nameEn ?? this.nameEn,
      seat: seat ?? this.seat,
      phone: phone ?? this.phone,
      isBoarded: isBoarded ?? this.isBoarded,
      boardedAt: clearBoardedAt ? null : (boardedAt ?? this.boardedAt),
      checkedInByDriver: checkedInByDriver ?? this.checkedInByDriver,
    );
  }
}
