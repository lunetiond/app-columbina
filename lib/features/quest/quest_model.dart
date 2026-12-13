class Quest {
  const Quest({
    required this.id,
    required this.title,
    required this.isDone,
    required this.createdAt,
  });

  final String id;
  final String title;
  final bool isDone;
  final DateTime createdAt;

  Quest copyWith({
    String? id,
    String? title,
    bool? isDone,
    DateTime? createdAt,
  }) =>
      Quest(
        id: id ?? this.id,
        title: title ?? this.title,
        isDone: isDone ?? this.isDone,
        createdAt: createdAt ?? this.createdAt,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'isDone': isDone,
        'createdAt': createdAt.millisecondsSinceEpoch,
      };

  factory Quest.fromMap(Map<dynamic, dynamic> map) => Quest(
        id: map['id'] as String,
        title: map['title'] as String,
        isDone: map['isDone'] as bool,
        createdAt:
            DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      );
}