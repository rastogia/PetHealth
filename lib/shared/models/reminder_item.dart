enum ReminderSourceType { vaccine, medication, visit }

class ReminderItem {
  const ReminderItem({
    required this.id,
    required this.petId,
    required this.petName,
    required this.sourceType,
    required this.title,
    required this.dueDate,
    this.subtitle,
  });

  final String id;
  final String petId;
  final String petName;
  final ReminderSourceType sourceType;
  final String title;
  final String? subtitle;
  final DateTime dueDate;

  bool get isOverdue => dueDate.isBefore(DateTime.now());
  bool get isDueSoon {
    final days = dueDate.difference(DateTime.now()).inDays;
    return days >= 0 && days <= 7;
  }
}
