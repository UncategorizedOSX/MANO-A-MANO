import 'package:material_ui/material_ui.dart';

enum StoryCategory {
  salud('Salud', Icons.favorite_outline),
  alimentacion('Alimentación', Icons.restaurant_outlined),
  vivienda('Vivienda', Icons.home_outlined),
  trabajo('Trabajo', Icons.work_outline),
  educacion('Educación', Icons.school_outlined),
  emergencia('Emergencia', Icons.warning_amber_outlined),
  discapacidad('Discapacidad', Icons.accessible_outlined),
  animales('Animales', Icons.pets_outlined),
  otro('Otro', Icons.more_horiz);

  const StoryCategory(this.label, this.icon);
  final String label;
  final IconData icon;

  static StoryCategory fromName(String name) =>
      StoryCategory.values.firstWhere((c) => c.name == name, orElse: () => otro);
}

enum StoryStatus {
  active('En curso'),
  completed('Objetivo cumplido'),
  closed('Cerrada'),
  hidden('Oculta por moderación');

  const StoryStatus(this.label);
  final String label;

  static StoryStatus fromName(String name) =>
      StoryStatus.values.firstWhere((s) => s.name == name, orElse: () => active);
}

enum PaymentMethod {
  none('Sin colecta económica'),
  link('Link de pago (Mercado Pago, PayPal, etc.)'),
  bankAlias('Alias / CBU / CVU');

  const PaymentMethod(this.label);
  final String label;

  String get dbName => this == bankAlias ? 'bank_alias' : name;

  static PaymentMethod fromDb(String v) =>
      v == 'bank_alias' ? bankAlias : (v == 'link' ? link : none);
}

double _toDouble(Object? v) => v == null ? 0 : (v as num).toDouble();

class Story {
  const Story({
    required this.id,
    required this.authorId,
    required this.authorAlias,
    this.authorAvatarUrl,
    required this.title,
    required this.body,
    required this.category,
    this.imageUrl,
    this.imagePath,
    this.location,
    this.goalAmount,
    required this.currency,
    required this.paymentMethod,
    this.paymentInfo,
    required this.raisedAmount,
    required this.contributorsCount,
    required this.supportsCount,
    required this.commentsCount,
    required this.status,
    required this.createdAt,
    this.completedAt,
    required this.supportedByMe,
    required this.savedByMe,
  });

  final String id;
  final String authorId;
  final String authorAlias;
  final String? authorAvatarUrl;
  final String title;
  final String body;
  final StoryCategory category;
  final String? imageUrl;
  final String? imagePath;
  final String? location;
  final double? goalAmount;
  final String currency;
  final PaymentMethod paymentMethod;
  final String? paymentInfo;
  final double raisedAmount;
  final int contributorsCount;
  final int supportsCount;
  final int commentsCount;
  final StoryStatus status;
  final DateTime createdAt;
  final DateTime? completedAt;
  final bool supportedByMe;
  final bool savedByMe;

  bool get hasGoal => goalAmount != null && goalAmount! > 0;
  bool get acceptsContributions =>
      status == StoryStatus.active && paymentMethod != PaymentMethod.none;

  /// Progreso 0..1 (puede superar 1 si se pasó el objetivo; la UI lo recorta).
  double get progress => hasGoal ? raisedAmount / goalAmount! : 0;

  factory Story.fromMap(Map<String, dynamic> m) => Story(
        id: m['id'] as String,
        authorId: m['author_id'] as String,
        authorAlias: (m['author_alias'] as String?) ?? 'Usuario',
        authorAvatarUrl: m['author_avatar_url'] as String?,
        title: m['title'] as String,
        body: m['body'] as String,
        category: StoryCategory.fromName(m['category'] as String),
        imageUrl: m['image_url'] as String?,
        imagePath: m['image_path'] as String?,
        location: (m['public_location'] ?? m['location_text']) as String?,
        goalAmount: m['goal_amount'] == null ? null : _toDouble(m['goal_amount']),
        currency: (m['currency'] as String?) ?? 'ARS',
        paymentMethod: PaymentMethod.fromDb((m['payment_method'] as String?) ?? 'none'),
        paymentInfo: m['payment_info'] as String?,
        raisedAmount: _toDouble(m['raised_amount']),
        contributorsCount: (m['contributors_count'] as int?) ?? 0,
        supportsCount: (m['supports_count'] as int?) ?? 0,
        commentsCount: (m['comments_count'] as int?) ?? 0,
        status: StoryStatus.fromName((m['status'] as String?) ?? 'active'),
        createdAt: DateTime.parse(m['created_at'] as String),
        completedAt: m['completed_at'] == null
            ? null
            : DateTime.parse(m['completed_at'] as String),
        supportedByMe: (m['supported_by_me'] as bool?) ?? false,
        savedByMe: (m['saved_by_me'] as bool?) ?? false,
      );

  Story copyWith({
    bool? supportedByMe,
    bool? savedByMe,
    int? supportsCount,
  }) =>
      Story(
        id: id,
        authorId: authorId,
        authorAlias: authorAlias,
        authorAvatarUrl: authorAvatarUrl,
        title: title,
        body: body,
        category: category,
        imageUrl: imageUrl,
        imagePath: imagePath,
        location: location,
        goalAmount: goalAmount,
        currency: currency,
        paymentMethod: paymentMethod,
        paymentInfo: paymentInfo,
        raisedAmount: raisedAmount,
        contributorsCount: contributorsCount,
        supportsCount: supportsCount ?? this.supportsCount,
        commentsCount: commentsCount,
        status: status,
        createdAt: createdAt,
        completedAt: completedAt,
        supportedByMe: supportedByMe ?? this.supportedByMe,
        savedByMe: savedByMe ?? this.savedByMe,
      );
}

class StoryUpdate {
  const StoryUpdate({required this.id, required this.body, required this.createdAt});
  final String id;
  final String body;
  final DateTime createdAt;

  factory StoryUpdate.fromMap(Map<String, dynamic> m) => StoryUpdate(
        id: m['id'] as String,
        body: m['body'] as String,
        createdAt: DateTime.parse(m['created_at'] as String),
      );
}

/// Datos que envía el formulario de creación/edición.
class StoryDraft {
  StoryDraft({
    required this.title,
    required this.body,
    required this.category,
    this.location,
    this.goalAmount,
    this.currency = 'ARS',
    this.paymentMethod = PaymentMethod.none,
    this.paymentInfo,
  });

  final String title;
  final String body;
  final StoryCategory category;
  final String? location;
  final double? goalAmount;
  final String currency;
  final PaymentMethod paymentMethod;
  final String? paymentInfo;

  Map<String, dynamic> toMap() => {
        'title': title.trim(),
        'body': body.trim(),
        'category': category.name,
        'location_text': (location?.trim().isEmpty ?? true) ? null : location!.trim(),
        'goal_amount': paymentMethod == PaymentMethod.none ? null : goalAmount,
        'currency': currency,
        'payment_method': paymentMethod.dbName,
        'payment_info': paymentMethod == PaymentMethod.none ? null : paymentInfo?.trim(),
      };
}
