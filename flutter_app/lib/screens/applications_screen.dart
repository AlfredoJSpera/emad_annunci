import 'dart:io';

import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import '../models/application.dart';
import '../models/job.dart';
import '../services/api_client.dart';

class ApplicationsScreen extends StatefulWidget {
  const ApplicationsScreen({
    required this.api,
    required this.job,
    required this.onSessionExpired,
    super.key,
  });

  final ApiClient api;
  final Job job;
  final Future<void> Function() onSessionExpired;

  @override
  State<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends State<ApplicationsScreen> {
  late Future<List<JobApplication>> _applications;
  int? _openingId;

  @override
  void initState() {
    super.initState();
    _applications = widget.api.fetchApplications(widget.job.id);
  }

  Future<void> _openCv(JobApplication application) async {
    setState(() => _openingId = application.id);
    try {
      final bytes = await widget.api.downloadCv(application.id);
      final directory = await getTemporaryDirectory();
      final filename = application.cvFilename.replaceAll(
        RegExp(r'[^A-Za-z0-9._-]'),
        '_',
      );
      final file = File('${directory.path}/${application.id}_$filename');
      await file.writeAsBytes(bytes, flush: true);
      final result = await OpenFilex.open(file.path, type: 'application/pdf');
      if (mounted && result.type != ResultType.done) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Nessuna app disponibile per aprire il PDF.'),
          ),
        );
      }
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        await widget.onSessionExpired();
        if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
        return;
      }
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Non riesco ad aprire il curriculum.')),
        );
      }
    } finally {
      if (mounted) setState(() => _openingId = null);
    }
  }

  Future<void> _refresh() async {
    final future = widget.api.fetchApplications(widget.job.id);
    setState(() => _applications = future);
    await future;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Candidature')),
    body: FutureBuilder<List<JobApplication>>(
      future: _applications,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          final expired =
              snapshot.error is ApiException &&
              (snapshot.error as ApiException).statusCode == 401;
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline_rounded, size: 38),
                  const SizedBox(height: 10),
                  Text(
                    expired
                        ? 'Sessione scaduta. Torna all’area azienda per accedere.'
                        : snapshot.error.toString(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  if (expired)
                    FilledButton(
                      onPressed: () async {
                        final navigator = Navigator.of(context);
                        await widget.onSessionExpired();
                        if (mounted) {
                          navigator.popUntil((route) => route.isFirst);
                        }
                      },
                      child: const Text('Torna agli annunci'),
                    )
                  else
                    OutlinedButton(
                      onPressed: () => setState(
                        () => _applications = widget.api.fetchApplications(
                          widget.job.id,
                        ),
                      ),
                      child: const Text('Riprova'),
                    ),
                ],
              ),
            ),
          );
        }
        final applications = snapshot.data ?? [];
        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 26),
            children: [
              Text(
                widget.job.title,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                '${applications.length} ${applications.length == 1 ? 'candidatura ricevuta' : 'candidature ricevute'}',
                style: const TextStyle(color: Color(0xFF61766E)),
              ),
              const SizedBox(height: 18),
              if (applications.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(22),
                    child: Column(
                      children: [
                        Icon(
                          Icons.mark_email_unread_outlined,
                          size: 34,
                          color: Color(0xFF146356),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Nessuna candidatura per ora',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Le nuove candidature compariranno qui.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              else
                for (final application in applications) ...[
                  _ApplicationCard(
                    application: application,
                    loading: _openingId == application.id,
                    onOpen: () => _openCv(application),
                  ),
                  const SizedBox(height: 10),
                ],
            ],
          ),
        );
      },
    ),
  );
}

class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard({
    required this.application,
    required this.loading,
    required this.onOpen,
  });

  final JobApplication application;
  final bool loading;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFFE8F3EE),
                foregroundColor: const Color(0xFF146356),
                child: Text(
                  application.firstName.isNotEmpty
                      ? application.firstName[0].toUpperCase()
                      : '?',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${application.firstName} ${application.lastName}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      application.email,
                      style: const TextStyle(color: Color(0xFF61766E)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: loading ? null : onOpen,
            icon: loading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.picture_as_pdf_outlined),
            label: Text(
              loading ? 'Apertura…' : 'Apri ${application.cvFilename}',
            ),
          ),
        ],
      ),
    ),
  );
}
