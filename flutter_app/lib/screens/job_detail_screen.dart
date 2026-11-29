import 'package:flutter/material.dart';

import '../models/job.dart';
import '../services/api_client.dart';
import 'application_form_screen.dart';

class JobDetailScreen extends StatelessWidget {
  const JobDetailScreen({required this.api, required this.job, super.key});

  final ApiClient api;
  final Job job;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Dettaglio annuncio')),
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => ListView(
          padding: EdgeInsets.symmetric(
            horizontal: constraints.maxWidth > 600 ? 64 : 22,
            vertical: 12,
          ),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFE7F2ED),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.work_outline_rounded,
                size: 38,
                color: Color(0xFF146356),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              job.companyName.toUpperCase(),
              style: const TextStyle(
                fontSize: 12,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w800,
                color: Color(0xFF537269),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              job.title,
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -1),
            ),
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'La posizione',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      job.description,
                      style: const TextStyle(
                        height: 1.6,
                        color: Color(0xFF4F665E),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ApplicationFormScreen(api: api, job: job),
                ),
              ),
              icon: const Icon(Icons.send_rounded),
              label: const Text('Candidati ora'),
            ),
            const SizedBox(height: 12),
            const Center(
              child: Text(
                'Non serve creare un account',
                style: TextStyle(color: Color(0xFF61766E)),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
