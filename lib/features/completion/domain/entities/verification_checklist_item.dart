class VerificationChecklistItem {
  final String id;
  final String title;
  final String description;
  final bool isCompleted;
  final bool isRequired;

  const VerificationChecklistItem({
    required this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
    this.isRequired = true,
  });

  VerificationChecklistItem copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    bool? isRequired,
  }) {
    return VerificationChecklistItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      isRequired: isRequired ?? this.isRequired,
    );
  }
}
