import 'package:flutter/material.dart';

import '../services/api_client.dart';

class CompanyAuthScreen extends StatefulWidget {
  const CompanyAuthScreen({
    required this.api,
    required this.onAuthenticated,
    super.key,
  });

  final ApiClient api;
  final VoidCallback onAuthenticated;

  @override
  State<CompanyAuthScreen> createState() => _CompanyAuthScreenState();
}

class _CompanyAuthScreenState extends State<CompanyAuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _companyName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _registering = false;
  bool _busy = false;
  bool _obscurePassword = true;
  String? _error;

  @override
  void dispose() {
    _companyName.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_registering) {
        await widget.api.registerCompany(
          companyName: _companyName.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
        );
      }
      await widget.api.login(
        email: _email.text.trim(),
        password: _password.text,
      );
      if (mounted) widget.onAuthenticated();
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => ListView(
      padding: EdgeInsets.symmetric(
        horizontal: constraints.maxWidth > 600 ? 70 : 20,
        vertical: 22,
      ),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF146356), Color(0xFF2F8572)],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.business_center_rounded,
                color: Colors.white,
                size: 30,
              ),
              const SizedBox(height: 16),
              Text(
                _registering
                    ? 'Fai spazio\na nuovi talenti.'
                    : 'Il tuo team\nparte da qui.',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 27,
                  height: 1.08,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                _registering
                    ? 'Crea l’account aziendale e pubblica il tuo primo annuncio.'
                    : 'Accedi per pubblicare annunci e consultare le candidature.',
                style: const TextStyle(color: Color(0xFFE2F1EB), height: 1.45),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Form(
          key: _formKey,
          child: Column(
            children: [
              if (_registering) ...[
                TextFormField(
                  controller: _companyName,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nome azienda',
                    prefixIcon: Icon(Icons.apartment_rounded),
                  ),
                  validator: (value) => (value?.trim().length ?? 0) < 2
                      ? 'Inserisci il nome dell’azienda'
                      : null,
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email aziendale',
                  prefixIcon: Icon(Icons.mail_outline_rounded),
                ),
                validator: (value) =>
                    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                        .hasMatch(value?.trim() ?? '')
                    ? null
                    : 'Inserisci un’email valida',
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _password,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
                validator: (value) {
                  if (_registering && (value?.length ?? 0) < 10) {
                    return 'Usa almeno 10 caratteri';
                  }
                  if ((value ?? '').isEmpty) return 'Inserisci la password';
                  return null;
                },
              ),
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: const Color(0xFFFFEDEA),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              _error!,
              style: const TextStyle(color: Color(0xFF893D33)),
            ),
          ),
        ],
        const SizedBox(height: 18),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: _busy
              ? const SizedBox(
                  height: 21,
                  width: 21,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(_registering ? 'Crea account e accedi' : 'Accedi'),
        ),
        const SizedBox(height: 5),
        TextButton(
          onPressed: _busy
              ? null
              : () => setState(() {
                  _registering = !_registering;
                  _error = null;
                }),
          child: Text(
            _registering
                ? 'Hai già un account? Accedi'
                : 'Nuova azienda? Crea un account',
          ),
        ),
      ],
    ),
  );
}
