import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../models/job.dart';
import '../services/api_client.dart';

class ApplicationFormScreen extends StatefulWidget {
  const ApplicationFormScreen({
    required this.api,
    required this.job,
    super.key,
  });

  final ApiClient api;
  final Job job;

  @override
  State<ApplicationFormScreen> createState() => _ApplicationFormScreenState();
}

class _ApplicationFormScreenState extends State<ApplicationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  Uint8List? _cvBytes;
  String? _cvFilename;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _chooseCv() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
      withData: true,
    );
    if (result == null || result.files.isEmpty || !mounted) return;
    final file = result.files.single;
    final bytes = file.bytes;
    if (bytes == null) {
      setState(() {
        _cvBytes = null;
        _cvFilename = null;
        _error = 'Non riesco a leggere il file. Seleziona di nuovo il PDF.';
      });
      return;
    }
    if (bytes.length > 10 * 1024 * 1024) {
      setState(() {
        _cvBytes = null;
        _cvFilename = null;
        _error = 'Il PDF deve essere più piccolo di 10 MB.';
      });
      return;
    }
    setState(() {
      _cvBytes = bytes;
      _cvFilename = file.name;
      _error = null;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_cvBytes == null || _cvFilename == null) {
      setState(() => _error = 'Allega il tuo curriculum in formato PDF.');
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await widget.api.submitApplication(
        jobId: widget.job.id,
        firstName: _firstName.text.trim(),
        lastName: _lastName.text.trim(),
        email: _email.text.trim(),
        cvBytes: _cvBytes!,
        filename: _cvFilename!,
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          icon: const Icon(
            Icons.check_circle_outline_rounded,
            size: 42,
            color: Color(0xFF146356),
          ),
          title: const Text('Candidatura inviata'),
          content: const Text(
            'Grazie! L’azienda ha ricevuto i tuoi dati e il curriculum.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Fatto'),
            ),
          ],
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Invia candidatura')),
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => ListView(
          padding: EdgeInsets.symmetric(
            horizontal: constraints.maxWidth > 600 ? 72 : 20,
            vertical: 12,
          ),
          children: [
            Text(
              'Un passo verso\nuna nuova opportunità.',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.6),
            ),
            const SizedBox(height: 8),
            Text(
              widget.job.title,
              style: const TextStyle(
                color: Color(0xFF527067),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 22),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  _field(
                    _firstName,
                    'Nome',
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 12),
                  _field(
                    _lastName,
                    'Cognome',
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 12),
                  _field(
                    _email,
                    'Email',
                    keyboardType: TextInputType.emailAddress,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: _sending ? null : _chooseCv,
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: _cvBytes == null
                        ? const Color(0xFFDCE6E0)
                        : const Color(0xFF75A697),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _cvBytes == null
                          ? Icons.upload_file_rounded
                          : Icons.picture_as_pdf_rounded,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _cvFilename ?? 'Allega il curriculum',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'PDF · massimo 10 MB',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF61766E),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.add_rounded),
                  ],
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 14),
              _InlineError(message: _error!),
            ],
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: _sending || _cvBytes == null ? null : _submit,
              icon: _sending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send_rounded),
              label: Text(
                _sending ? 'Invio in corso…' : 'Invia la candidatura',
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'I tuoi dati saranno condivisi solo con l’azienda che ha pubblicato questo annuncio.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: Color(0xFF6C8079),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    ),
  );

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) => TextFormField(
    controller: controller,
    keyboardType: keyboardType,
    textCapitalization: textCapitalization,
    decoration: InputDecoration(labelText: label),
    validator: (value) {
      final text = value?.trim() ?? '';
      if (text.isEmpty) return 'Campo obbligatorio';
      if (label == 'Email' &&
          !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(text)) {
        return 'Inserisci un’email valida';
      }
      return null;
    },
  );
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFFFFEDEA),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        const Icon(Icons.error_outline, color: Color(0xFFB34B3C), size: 19),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(color: Color(0xFF893D33)),
          ),
        ),
      ],
    ),
  );
}
