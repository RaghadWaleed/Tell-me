enum AnnouncementType {
  breakStarted,
  urgentAlert,
  fiveMinWarning,
  timesUp,
  info,
}

class AnnouncementModel {
  final String id;
  final String titleAr;
  final String titleEn;
  final String messageAr;
  final String messageEn;
  final DateTime timestamp;
  final bool isUrgent;
  final AnnouncementType type;
  final bool isRead;

  const AnnouncementModel({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.messageAr,
    required this.messageEn,
    required this.timestamp,
    this.isUrgent = false,
    this.type = AnnouncementType.info,
    this.isRead = false,
  });

  String getTitle(bool isArabic) => isArabic ? titleAr : titleEn;
  String getMessage(bool isArabic) => isArabic ? messageAr : messageEn;

  AnnouncementModel copyWith({
    String? id,
    String? titleAr,
    String? titleEn,
    String? messageAr,
    String? messageEn,
    DateTime? timestamp,
    bool? isUrgent,
    AnnouncementType? type,
    bool? isRead,
  }) {
    return AnnouncementModel(
      id: id ?? this.id,
      titleAr: titleAr ?? this.titleAr,
      titleEn: titleEn ?? this.titleEn,
      messageAr: messageAr ?? this.messageAr,
      messageEn: messageEn ?? this.messageEn,
      timestamp: timestamp ?? this.timestamp,
      isUrgent: isUrgent ?? this.isUrgent,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
    );
  }
}
