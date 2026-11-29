import 'package:flutter/material.dart';

import '../models/job.dart';
import '../services/api_client.dart';
import 'applications_screen.dart';
import 'job_form_screen.dart';

class CompanyDashboardScreen extends StatefulWidget {
  const CompanyDashboardScreen({
    required this.api,
    required this.onLogout,
    super.key,
  });

  final ApiClient api;
  final Future<void> Function() onLogout;

  @override
  State<CompanyDashboardScreen> createState() => _CompanyDashboardScreenState();
}

class _CompanyDashboardScreenState extends State<CompanyDashboardScreen> {
  late Future<List<Job>> _jobs;

  @override
  void initState() {
    super.initState();
    _jobs = widget.api.fetchMyJobs();
  }

  Future<void> _refresh() async {
    final future = widget.api.fetchMyJobs();
    setState(() => _jobs = future);
    await future;
  }

  Future<void> _createJob() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            JobFormScreen(api: widget.api, onSessionExpired: widget.onLogout),
      ),
    );
    if (created == true && mounted) await _refresh();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Job>>(
    future: _jobs,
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
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 42,
                  color: Color(0xFF146356),
                ),
                const SizedBox(height: 14),
                Text(
                  expired
                      ? 'La sessione è scaduta'
                      : 'Non riesco a caricare i tuoi annunci',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  expired
                      ? 'Accedi di nuovo per continuare.'
                      : snapshot.error.toString(),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: expired
                      ? widget.onLogout
                      : () => setState(() => _jobs = widget.api.fetchMyJobs()),
                  child: Text(expired ? 'Torna al login' : 'Riprova'),
                ),
              ],
            ),
          ),
        );
      }
      final jobs = snapshot.data ?? [];
      return RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AREA AZIENDA',
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF5B766D),
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'I tuoi annunci',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Esci',
                  onPressed: widget.onLogout,
                  icon: const Icon(Icons.logout_rounded),
                ),
              ],
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _createJob,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Pubblica un annuncio'),
            ),
            const SizedBox(height: 20),
            if (jobs.isEmpty)
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.campaign_outlined,
                      size: 36,
                      color: Color(0xFF146356),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Ancora nessun annuncio',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Pubblica una posizione per iniziare a ricevere candidature.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else ...[
              Text(
                '${jobs.length} ${jobs.length == 1 ? 'annuncio pubblicato' : 'annunci pubblicati'}',
                style: const TextStyle(
                  color: Color(0xFF5B766D),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              for (final job in jobs) ...[
                _CompanyJobCard(
                  job: job,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ApplicationsScreen(
                        api: widget.api,
                        job: job,
                        onSessionExpired: widget.onLogout,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ],
        ),
      );
    },
  );
}

class _CompanyJobCard extends StatelessWidget {
  const _CompanyJobCard({required this.job, required this.onTap});

  final Job job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F3EE),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.work_outline_rounded,
                color: Color(0xFF146356),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    job.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Tocca per vedere le candidature',
                    style: TextStyle(fontSize: 12, color: Color(0xFF61766E)),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    ),
  );
}
