class ItemModel {
  const ItemModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.isCompleted,
  });

  factory ItemModel.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString() ?? '';
    final userId = json['userId']?.toString();
    final rawSubtitle = json['subtitle'] as String?;

    return ItemModel(
      id: id,
      title: json['title'] as String? ?? '',
      subtitle: rawSubtitle ??
          (userId != null ? 'User #$userId • Todo #$id' : 'Todo #$id'),
      isCompleted:
          json['completed'] as bool? ?? json['is_completed'] as bool? ?? false,
    );
  }

  final String id;
  final String title;
  final String subtitle;
  final bool isCompleted;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'completed': isCompleted,
    };
  }

  ItemModel copyWith({
    String? id,
    String? title,
    String? subtitle,
    bool? isCompleted,
  }) {
    return ItemModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ItemModel &&
        other.id == id &&
        other.title == title &&
        other.subtitle == subtitle &&
        other.isCompleted == isCompleted;
  }

  @override
  int get hashCode => Object.hash(id, title, subtitle, isCompleted);
}
