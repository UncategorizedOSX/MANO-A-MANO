import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/utils/errors.dart';
import '../../../core/widgets/common.dart';
import '../../stories/data/story_providers.dart';
import '../../stories/domain/story.dart';
import '../data/contribution_repository.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/brand/illustration.dart';

/// Flujo honesto de colaboración:
/// 1) Se muestran los datos de cobro que publicó el autor.
/// 2) La persona paga por fuera (Mercado Pago, transferencia, etc.).
/// 3) Registra su aporte; el autor lo confirma al recibirlo.
class ContributeScreen extends ConsumerStatefulWidget {
  const ContributeScreen({super.key, required this.storyId});
  final String storyId;

  @override
  ConsumerState<ContributeScreen> createState() => _ContributeScreenState();
}

class _ContributeScreenState extends ConsumerState<ContributeScreen> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _message = TextEditingController();
  bool _anonymous = false;
  bool _sending = false;

  @override
  void dispose() {
    _amount.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _openLink(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https') {
      showSnack(context, 'El link no es válido.');
      return;
    }
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) && mounted) {
      showSnack(context, 'No se pudo abrir el link.');
    }
  }

  Future<void> _submit(Story s) async {
    if (!_form.currentState!.validate()) return;
    setState(() => _sending = true);
    try {
      await ref
          .read(contributionRepositoryProvider)
          .register(
            storyId: s.id,
            amount: double.parse(_amount.text.replaceAll('.', '').replaceAll(',', '.')),
            message: _message.text,
            anonymous: _anonymous,
          );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: const IllustrationView(Illustration.acompanar, height: 110),
          title: const Text('¡Gracias por tender una mano!'),
          content: Text(
            '@${s.authorAlias} va a confirmar tu aporte cuando lo reciba. '
            'Recién entonces se sumará al total reunido.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Volver a la historia')),
          ],
        ),
      );
      ref.invalidate(storyContributionsProvider(s.id));
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(storyDetailProvider(widget.storyId));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Colaborar')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(error: e),
        data: (s) {
          if (!s.acceptsContributions) {
            return const EmptyState(
              icon: AppIcons.info,
              title: 'Esta historia no está recibiendo colaboraciones económicas',
              message: 'Igual podés acompañar, comentar y compartirla.',
            );
          }
          return Form(
            key: _form,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(s.title, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 16),
                  FundingProgress(
                    raised: s.raisedAmount,
                    goal: s.goalAmount,
                    currency: s.currency,
                    contributors: s.contributorsCount,
                  ),
                  const SizedBox(height: 24),
                  _Step(
                    number: 1,
                    title: 'Enviá tu aporte directamente a @${s.authorAlias}',
                    child: Card(
                      margin: const EdgeInsets.only(top: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.paymentMethod.label, style: theme.textTheme.labelLarge),
                            const SizedBox(height: 8),
                            SelectableText(
                              s.paymentInfo ?? '',
                              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                                  onPressed: () {
                                    Clipboard.setData(ClipboardData(text: s.paymentInfo ?? ''));
                                    showSnack(context, 'Copiado');
                                  },
                                  icon: const Icon(AppIcons.copy, size: 18),
                                  label: const Text('Copiar'),
                                ),
                                if (s.paymentMethod == PaymentMethod.link) ...[
                                  const SizedBox(width: 8),
                                  FilledButton.icon(
                                    style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                                    onPressed: () => _openLink(s.paymentInfo!),
                                    icon: const Icon(AppIcons.openExternal, size: 18),
                                    label: const Text('Abrir link'),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'MANO A MANO no procesa pagos ni verifica la identidad de quien publica. '
                    'Colaborá sólo si confiás en la historia. Si algo te parece sospechoso, denuncialo.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 24),
                  _Step(
                    number: 2,
                    title: 'Registrá tu aporte',
                    child: Column(
                      children: [
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _amount,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Monto enviado', prefixText: r'$ '),
                          validator: (v) {
                            final n = double.tryParse((v ?? '').replaceAll('.', '').replaceAll(',', '.'));
                            if (n == null || n <= 0) return 'Ingresá el monto que enviaste';
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _message,
                          maxLength: 500,
                          maxLines: 3,
                          decoration: const InputDecoration(labelText: 'Mensaje de apoyo (opcional)'),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          value: _anonymous,
                          onChanged: (v) => setState(() => _anonymous = v),
                          title: const Text('Aporte anónimo'),
                          subtitle: const Text('El autor no verá tu alias.'),
                        ),
                        const SizedBox(height: 8),
                        FilledButton(
                          onPressed: _sending ? null : () => _submit(s),
                          child: _sending
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(strokeWidth: 2.5),
                                )
                              : const Text('Ya envié mi aporte'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.title, required this.child});
  final int number;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(radius: 14, child: Text('$number')),
            const SizedBox(width: 10),
            Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
          ],
        ),
        child,
      ],
    );
  }
}
