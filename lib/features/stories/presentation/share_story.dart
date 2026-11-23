import 'package:share_plus/share_plus.dart';

import '../../../core/config/env.dart';
import '../../../core/utils/formatters.dart';
import '../domain/story.dart';

Future<void> shareStory(Story s) {
  final excerpt = s.body.length > 180 ? '${s.body.substring(0, 180)}…' : s.body;
  final b = StringBuffer()
    ..writeln('🤝 ${s.title}')
    ..writeln()
    ..writeln(excerpt);
  if (s.hasGoal) {
    b
      ..writeln()
      ..writeln(
        'Reunido: ${formatMoney(s.raisedAmount, s.currency)} '
        'de ${formatMoney(s.goalAmount!, s.currency)}',
      );
  }
  b
    ..writeln()
    ..writeln(
      shareBaseUrl.isNotEmpty
          ? '$shareBaseUrl/${s.id}'
          : 'Encontrá esta historia de @${s.authorAlias} en MANO A MANO.',
    )
    ..write('Una historia puede cambiar una vida. Una mano puede hacer la diferencia.');
  return SharePlus.instance.share(ShareParams(text: b.toString(), subject: s.title));
}
