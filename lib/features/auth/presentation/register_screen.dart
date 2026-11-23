import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/errors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/common.dart';
import '../data/auth_repository.dart';
import '../../../core/theme/app_icons.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _alias = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _password2 = TextEditingController();
  DateTime? _birthDate;
  bool _acceptTerms = false;
  bool _loading = false;
  bool _obscure = true;

  @override
  void dispose() {
    for (final c in [_alias, _email, _password, _password2]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 25),
      firstDate: DateTime(now.year - 110),
      lastDate: now,
      helpText: 'Fecha de nacimiento',
      initialEntryMode: DatePickerEntryMode.input,
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (_birthDate == null) {
      showSnack(context, 'Ingresá tu fecha de nacimiento');
      return;
    }
    if (!Validators.isAdult(_birthDate!)) {
      showSnack(context, 'Tenés que ser mayor de 18 años para registrarte.');
      return;
    }
    if (!_acceptTerms) {
      showSnack(context, 'Tenés que aceptar los términos y la política de privacidad');
      return;
    }
    setState(() => _loading = true);
    final repo = ref.read(authRepositoryProvider);
    try {
      if (!await repo.isAliasAvailable(_alias.text)) {
        if (mounted) showSnack(context, 'Ese alias ya está en uso. Probá con otro.');
        return;
      }
      final loggedIn = await repo.signUp(
        email: _email.text,
        password: _password.text,
        alias: _alias.text,
        birthDate: _birthDate!,
      );
      if (!mounted) return;
      if (!loggedIn) {
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            icon: const Icon(AppIcons.emailSent, size: 40),
            title: const Text('Revisá tu email'),
            content: Text('Te enviamos un enlace a ${_email.text.trim()} para confirmar tu cuenta.'),
            actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Entendido'))],
          ),
        );
        if (mounted) context.go('/login');
      }
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Sólo pedimos lo mínimo. Tu alias es tu identidad pública: '
                'tu email y tu fecha de nacimiento nunca se muestran.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _alias,
                maxLength: 30,
                decoration: const InputDecoration(
                  labelText: 'Alias público',
                  prefixText: '@',
                  prefixIcon: Icon(AppIcons.profile),
                ),
                validator: Validators.alias,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(AppIcons.email)),
                validator: Validators.email,
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _pickBirthDate,
                borderRadius: BorderRadius.circular(14),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Fecha de nacimiento',
                    prefixIcon: Icon(AppIcons.birthday),
                    helperText: 'Tenés que ser mayor de 18 años',
                  ),
                  child: Text(
                    _birthDate == null ? 'Seleccionar' : DateFormat('dd/MM/yyyy').format(_birthDate!),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _password,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  helperText: 'Mínimo 8 caracteres, con letras y números',
                  prefixIcon: const Icon(AppIcons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(_obscure ? AppIcons.visibility : AppIcons.visibilityOff),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                validator: Validators.password,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _password2,
                obscureText: _obscure,
                decoration: const InputDecoration(
                  labelText: 'Repetir contraseña',
                  prefixIcon: Icon(AppIcons.lock),
                ),
                validator: (v) => v != _password.text ? 'Las contraseñas no coinciden' : null,
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _acceptTerms,
                onChanged: (v) => setState(() => _acceptTerms = v ?? false),
                title: const Text(
                  'Declaro ser mayor de 18 años y acepto los términos de uso '
                  'y la política de privacidad.',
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
                    : const Text('Crear cuenta'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
