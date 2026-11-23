// Los nombres de los enums coinciden con los valores guardados en la base.
// ignore_for_file: constant_identifier_names

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';

/// Las 10 categorías. El `name` coincide con `story_categories.slug`.
enum StoryCategory {
  salud('Salud', AppIcons.catSalud),
  alimentacion('Alimentación', AppIcons.catAlimentacion),
  vivienda('Vivienda', AppIcons.catVivienda),
  emergencias('Emergencias', AppIcons.catEmergencias),
  familia('Familia', AppIcons.catFamilia),
  trabajo('Trabajo', AppIcons.catTrabajo),
  educacion('Educación', AppIcons.catEducacion),
  infancia('Infancia', AppIcons.catInfancia),
  adultos_mayores('Adultos mayores', AppIcons.catAdultosMayores),
  otros('Otros', AppIcons.catOtros);

  const StoryCategory(this.label, this.icon);
  final String label;
  final IconData icon;

  static StoryCategory fromName(String name) =>
      StoryCategory.values.firstWhere((c) => c.name == name, orElse: () => otros);
}

/// Urgencia DECLARADA por quien publica. La app nunca la calcula ni la infla.
enum Urgency {
  canWait(1, 'Puede esperar'),
  soon(2, 'Lo antes posible'),
  urgent(3, 'Urgente');

  const Urgency(this.level, this.label);
  final int level;
  final String label;

  static Urgency fromLevel(int? l) => Urgency.values.firstWhere((u) => u.level == l, orElse: () => canWait);
}

/// Formas en que la persona necesita recibir ayuda.
enum HelpType {
  dinero('Dinero', AppIcons.helpMoney),
  alimentos('Alimentos', AppIcons.helpFood),
  ropa('Ropa', AppIcons.helpClothes),
  medicamentos('Medicamentos', AppIcons.helpMedicine),
  trabajo('Trabajo', AppIcons.helpWork),
  vivienda('Lugar donde quedarse', AppIcons.helpHousing),
  acompanamiento('Acompañamiento', AppIcons.helpCompany),
  difusion('Difusión', AppIcons.helpSpread),
  otra('Otra', AppIcons.catOtros);

  const HelpType(this.label, this.icon);
  final String label;
  final IconData icon;

  static List<HelpType> fromList(Object? v) => [
    for (final e in (v as List?) ?? const []) ...HelpType.values.where((h) => h.name == e),
  ];
}

enum StoryStatus {
  active('En curso'),
  completed('Necesidad resuelta'),
  closed('Solicitud cerrada'),
  hidden('Limitada por moderación');

  const StoryStatus(this.label);
  final String label;

  static StoryStatus fromName(String name) =>
      StoryStatus.values.firstWhere((s) => s.name == name, orElse: () => active);
}

enum PaymentMethod {
  none('No necesito colaboración económica'),
  link('Link de pago (Mercado Pago u otro)'),
  bankAlias('Alias / CBU / CVU');

  const PaymentMethod(this.label);
  final String label;

  String get dbName => this == bankAlias ? 'bank_alias' : name;

  static PaymentMethod fromDb(String v) => v == 'bank_alias' ? bankAlias : (v == 'link' ? link : none);
}

/// Ordenamientos del prompt. Ninguno oculta historias: sólo cambian el orden
/// (salvo "necesitan colaboración", que es un filtro explícito del usuario).
enum StorySort {
  recent('Más recientes', AppIcons.schedule),
  mostAccompanied('Más acompañadas', AppIcons.accompany),
  urgency('Mayor urgencia declarada', AppIcons.urgent),
  needsFunding('Todavía necesitan colaboración', AppIcons.savings);

  const StorySort(this.label, this.icon);
  final String label;
  final IconData icon;
}

enum UpdateKind {
  novedad('Novedad', AppIcons.update),
  ayuda_recibida('Recibí ayuda', AppIcons.helpReceived),
  resuelta('Necesidad resuelta', AppIcons.resolved),
  agradecimiento('Agradecimiento', AppIcons.thanks);

  const UpdateKind(this.label, this.icon);
  final String label;
  final IconData icon;

  static UpdateKind fromName(String? n) =>
      UpdateKind.values.firstWhere((k) => k.name == n, orElse: () => novedad);
}

double _toDouble(Object? v) => v == null ? 0 : (v as num).toDouble();
DateTime? _date(Object? v) => v == null ? null : DateTime.parse(v as String);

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
    this.imageThumbUrl,
    this.imageThumbPath,
    this.imageBlurHash,
    this.imageAspect,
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
    required this.urgency,
    this.urgencyReason,
    required this.helpTypes,
    this.helpDescription,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
    this.fundingUpdatedAt,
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
  final String? imageThumbUrl;
  final String? imageThumbPath;
  final String? imageBlurHash;
  final double? imageAspect;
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
  final Urgency urgency;
  final String? urgencyReason;
  final List<HelpType> helpTypes;
  final String? helpDescription;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;
  final DateTime? fundingUpdatedAt;
  final bool supportedByMe;
  final bool savedByMe;

  bool get hasImage => imageUrl != null;

  /// Rutas de Storage de esta historia (para borrarlas al reemplazar o eliminar).
  List<String> get storagePaths => [?imagePath, ?imageThumbPath];

  bool get hasGoal => goalAmount != null && goalAmount! > 0;
  bool get wantsMoney => paymentMethod != PaymentMethod.none;
  bool get acceptsContributions => status == StoryStatus.active && wantsMoney;
  bool get needsFunding => acceptsContributions && (!hasGoal || raisedAmount < goalAmount!);

  /// Progreso 0..n (la UI lo recorta a 1 en la barra).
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
    imageThumbUrl: m['image_thumb_url'] as String?,
    imageThumbPath: m['image_thumb_path'] as String?,
    imageBlurHash: m['image_blurhash'] as String?,
    imageAspect: m['image_aspect'] == null ? null : _toDouble(m['image_aspect']),
    location: m['location_text'] as String?,
    goalAmount: m['goal_amount'] == null ? null : _toDouble(m['goal_amount']),
    currency: (m['currency'] as String?) ?? 'ARS',
    paymentMethod: PaymentMethod.fromDb((m['payment_method'] as String?) ?? 'none'),
    paymentInfo: m['payment_info'] as String?,
    raisedAmount: _toDouble(m['raised_amount']),
    contributorsCount: (m['contributors_count'] as int?) ?? 0,
    supportsCount: (m['supports_count'] as int?) ?? 0,
    commentsCount: (m['comments_count'] as int?) ?? 0,
    status: StoryStatus.fromName((m['status'] as String?) ?? 'active'),
    urgency: Urgency.fromLevel(m['urgency_level'] as int?),
    urgencyReason: m['urgency_reason'] as String?,
    helpTypes: HelpType.fromList(m['help_types']),
    helpDescription: m['help_description'] as String?,
    createdAt: DateTime.parse(m['created_at'] as String),
    updatedAt: _date(m['updated_at']) ?? DateTime.parse(m['created_at'] as String),
    completedAt: _date(m['completed_at']),
    fundingUpdatedAt: _date(m['funding_updated_at']),
    supportedByMe: (m['supported_by_me'] as bool?) ?? false,
    savedByMe: (m['saved_by_me'] as bool?) ?? false,
  );

  Story copyWith({bool? supportedByMe, bool? savedByMe, int? supportsCount}) => Story(
    id: id,
    authorId: authorId,
    authorAlias: authorAlias,
    authorAvatarUrl: authorAvatarUrl,
    title: title,
    body: body,
    category: category,
    imageUrl: imageUrl,
    imagePath: imagePath,
    imageThumbUrl: imageThumbUrl,
    imageThumbPath: imageThumbPath,
    imageBlurHash: imageBlurHash,
    imageAspect: imageAspect,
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
    urgency: urgency,
    urgencyReason: urgencyReason,
    helpTypes: helpTypes,
    helpDescription: helpDescription,
    createdAt: createdAt,
    updatedAt: updatedAt,
    completedAt: completedAt,
    fundingUpdatedAt: fundingUpdatedAt,
    supportedByMe: supportedByMe ?? this.supportedByMe,
    savedByMe: savedByMe ?? this.savedByMe,
  );
}

class StoryUpdate {
  const StoryUpdate({required this.id, required this.body, required this.kind, required this.createdAt});
  final String id;
  final String body;
  final UpdateKind kind;
  final DateTime createdAt;

  factory StoryUpdate.fromMap(Map<String, dynamic> m) => StoryUpdate(
    id: m['id'] as String,
    body: m['body'] as String,
    kind: UpdateKind.fromName(m['kind'] as String?),
    createdAt: DateTime.parse(m['created_at'] as String),
  );
}

/// Datos del formulario "Contá tu historia" (crear y editar).
class StoryDraft {
  StoryDraft({
    required this.title,
    required this.body,
    required this.category,
    required this.helpTypes,
    this.urgency = Urgency.canWait,
    this.urgencyReason,
    this.helpDescription,
    this.location,
    this.goalAmount,
    this.currency = 'ARS',
    this.paymentMethod = PaymentMethod.none,
    this.paymentInfo,
  });

  final String title;
  final String body;
  final StoryCategory category;
  final List<HelpType> helpTypes;
  final Urgency urgency;
  final String? urgencyReason;
  final String? helpDescription;
  final String? location;
  final double? goalAmount;
  final String currency;
  final PaymentMethod paymentMethod;
  final String? paymentInfo;

  static String? _clean(String? v) => (v == null || v.trim().isEmpty) ? null : v.trim();

  Map<String, dynamic> toMap() {
    final types = {...helpTypes};
    // Si pide colaboración económica, "dinero" forma parte de la ayuda.
    if (paymentMethod != PaymentMethod.none) types.add(HelpType.dinero);
    return {
      'title': title.trim(),
      'body': body.trim(),
      'category': category.name,
      'help_types': [
        for (final h in HelpType.values)
          if (types.contains(h)) h.name,
      ],
      'urgency_level': urgency.level,
      'urgency_reason': _clean(urgencyReason),
      'help_description': _clean(helpDescription),
      'location_text': _clean(location),
      'goal_amount': paymentMethod == PaymentMethod.none ? null : goalAmount,
      'currency': currency,
      'payment_method': paymentMethod.dbName,
      'payment_info': paymentMethod == PaymentMethod.none ? null : _clean(paymentInfo),
    };
  }
}
