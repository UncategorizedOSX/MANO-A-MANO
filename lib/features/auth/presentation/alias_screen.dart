import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/brand/brand_mark.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/errors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/common.dart';
import '../../stories/presentation/community_rules.dart';
import '../data/auth_repository.dart';

/// Entrada a la comunidad: sólo un alias. Sin email, sin contraseña, sin documentos.
class AliasScreen extends ConsumerStatefulWidget {
  const AliasScreen({super.key});

  @override
  ConsumerState<AliasScreen> createState() => _AliasScreenState();
}

class _AliasScreenState extends ConsumerState<AliasScreen> {
  final _form = GlobalKey<FormState>();
  final _alias = TextEditingController();
  bool _adult = false;
  bool _rules = false;
  bool _loading = false;

  @override
  void dispose() {
    _alias.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (!_adult) {
      showSnack(context, 'MANO A MANO es sólo para personas mayores de 18 años.');
      return;
    }
    if (!_rules) {
      showSnack(context, 'Para entrar, aceptá las reglas de la comunidad.');
      return;
    }
    setState(() => _loading = true);
    final repo = ref.read(authRepositoryProvider);
    try {
      if (!await repo.isAliasAvailable(_alias.text)) {
        if (mounted) showSnack(context, 'Ese alias ya está en uso. Probá con otro.');
        return;
      }
      await repo.enterWithAlias(_alias.text);
      // El router detecta la sesión y abre el inicio.
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: BrandMark(size: 64)),
              const SizedBox(height: 18),
              Text('Elegí tu alias', textAlign: TextAlign.center, style: AppTheme.display(context, size: 30)),
              const SizedBox(height: 8),
              Text(
                'Es tu nombre en la comunidad. No te pedimos email, teléfono ni documentos.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant, height: 1.45),
              ),
              const SizedBox(height: 28),
              TextFormField(
                controller: _alias,
                maxLength: 30,
                autofocus: true,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: const InputDecoration(
                  labelText: 'Alias',
                  prefixText: '@',
                  prefixIcon: Icon(AppIcons.person),
                  helperText: 'Letras, números, punto o guion bajo.',
                ),
                validator: Validators.alias,
              ),
              const SizedBox(height: 12),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _adult,
                onChanged: (v) => setState(() => _adult = v ?? false),
                title: const Text('Soy mayor de 18 años'),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _rules,
                onChanged: (v) => setState(() => _rules = v ?? false),
                title: const Text('Acepto las reglas de la comunidad'),
                subtitle: Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: () => showCommunityRules(context),
                    child: const Text('Leer las reglas'),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : const Text('Entrar a MANO A MANO'),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(AppIcons.info, size: 20, color: scheme.onSurfaceVariant),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Tu cuenta queda guardada en este teléfono. Si querés no perderla al cambiar de '
                        'celular, después podés protegerla con un email desde Configuración.',
                        style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.push('/login'),
                child: const Text('Ya protegí mi cuenta con email'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
