import 'package:flutter/material.dart';

import '../services/api_client.dart';

class JobFormScreen extends StatefulWidget {
  const JobFormScreen({
    required this.api,
    required this.onSessionExpired,
    super.key,
  });

  final ApiClient api;
  final Future<void> Function() onSessionExpired;

  @override
  State<JobFormScreen> createState() => _JobFormScreenState();
}

class _JobFormScreenState extends State<JobFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.api.createJob(
        title: _title.text.trim(),
        description: _description.text.trim(),
      );
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        await widget.onSessionExpired();
        if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
      } else if (mounted) {
        setState(() => _error = error.message);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Nuovo annuncio')),
    body: LayoutBuilder(
      builder: (context, constraints) => ListView(
        padding: EdgeInsets.symmetric(
          horizontal: constraints.maxWidth > 600 ? 72 : 20,
          vertical: 16,
        ),
        children: [
          const Text(
            'Racconta chi state cercando.',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 7),
          const Text(
            'Il tuo annuncio sarà visibile subito nella bacheca pubblica.',
            style: TextStyle(color: Color(0xFF61766E)),
          ),
          const SizedBox(height: 22),
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _title,
                  maxLength: 160,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Titolo posizione',
                    prefixIcon: Icon(Icons.work_outline_rounded),
                  ),
                  validator: (value) => (value?.trim().length ?? 0) < 3
                      ? 'Inserisci un titolo di almeno 3 caratteri'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _description,
                  minLines: 7,
                  maxLines: 12,
                  maxLength: 12000,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Descrizione',
                    alignLabelWithHint: true,
                    hintText: 'Descrivi il ruolo, le responsabilità e le competenze richieste…',
                  ),
                  validator: (value) => (value?.trim().length ?? 0) < 10
                      ? 'Aggiungi una descrizione più completa'
                      : null,
                ),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: const TextStyle(color: Color(0xFFB34B3C))),
          ],
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.publish_rounded),
            label: Text(_saving ? 'Pubblicazione…' : 'Pubblica annuncio'),
          ),
        ],
      ),
    ),
  );
}
