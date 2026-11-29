import 'package:flutter/material.dart';

import '../models/job.dart';
import '../services/api_client.dart';
import '../services/session_store.dart';
import 'company_auth_screen.dart';
import 'company_dashboard_screen.dart';
import 'job_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({required this.api, super.key});

  final ApiClient api;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTab = 0;
  bool _checkingSession = true;
  bool _signedIn = false;

  @override
  void initState() {
    super.initState();
    _readSession();
  }

  Future<void> _readSession() async {
    final token = await const SessionStore().readToken();
    if (!mounted) return;
    setState(() {
      _signedIn = token != null;
      _checkingSession = false;
    });
  }

  void _onAuthenticated() => setState(() => _signedIn = true);

  Future<void> _onLogout() async {
    await const SessionStore().clear();
    if (!mounted) return;
    setState(() {
      _signedIn = false;
      _selectedTab = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isPublic = _selectedTab == 0;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.work_outline_rounded,
                color: Colors.white,
                size: 21,
              ),
            ),
            const SizedBox(width: 11),
            const Text(
              'bacheca.',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        actions: [
          if (isPublic)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: TextButton.icon(
                onPressed: () => setState(() => _selectedTab = 1),
                icon: const Icon(Icons.business_center_outlined, size: 18),
                label: const Text('Aziende'),
              ),
            ),
        ],
      ),
      body: _selectedTab == 0
          ? _JobBoard(
              api: widget.api,
              onCompanyArea: () => setState(() => _selectedTab = 1),
            )
          : _checkingSession
          ? const Center(child: CircularProgressIndicator())
          : _signedIn
          ? CompanyDashboardScreen(api: widget.api, onLogout: _onLogout)
          : CompanyAuthScreen(
              api: widget.api,
              onAuthenticated: _onAuthenticated,
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() => _selectedTab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.search_rounded),
            label: 'Annunci',
          ),
          NavigationDestination(
            icon: Icon(Icons.apartment_rounded),
            label: 'Area azienda',
          ),
        ],
      ),
    );
  }
}

class _JobBoard extends StatefulWidget {
  const _JobBoard({required this.api, required this.onCompanyArea});

  final ApiClient api;
  final VoidCallback onCompanyArea;

  @override
  State<_JobBoard> createState() => _JobBoardState();
}

class _JobBoardState extends State<_JobBoard> {
  late Future<List<Job>> _jobs;

  @override
  void initState() {
    super.initState();
    _jobs = widget.api.fetchJobs();
  }

  Future<void> _refresh() async {
    final refreshed = widget.api.fetchJobs();
    setState(() => _jobs = refreshed);
    await refreshed;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Job>>(
    future: _jobs,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return _MessageState(
          icon: Icons.wifi_off_rounded,
          title: 'Non riesco a caricare gli annunci',
          message: snapshot.error.toString(),
          action: FilledButton.icon(
            onPressed: () => setState(() => _jobs = widget.api.fetchJobs()),
            icon: const Icon(Icons.refresh),
            label: const Text('Riprova'),
          ),
        );
      }
      final jobs = snapshot.data ?? [];
      if (jobs.isEmpty) {
        return _MessageState(
          icon: Icons.work_outline_rounded,
          title: 'La prossima opportunità parte qui',
          message: 'Non ci sono ancora annunci. Le aziende possono pubblicare la prima posizione.',
          action: FilledButton.icon(
            onPressed: widget.onCompanyArea,
            icon: const Icon(Icons.add_business_rounded),
            label: const Text('Sei un’azienda?'),
          ),
        );
      }
      return RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            const SizedBox(height: 10),
            const Text(
              'IL TUO PROSSIMO PASSO',
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w800,
                color: Color(0xFF5B766D),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Trova il lavoro\nche fa per te.',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                height: 1.05,
                letterSpacing: -1.2,
                color: const Color(0xFF17332E),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${jobs.length} ${jobs.length == 1 ? 'opportunità aperta' : 'opportunità aperte'}',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 22),
            for (final job in jobs) ...[
              _JobCard(
                job: job,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => JobDetailScreen(api: widget.api, job: job),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      );
    },
  );
}

class _JobCard extends StatelessWidget {
  const _JobCard({required this.job, required this.onTap});

  final Job job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F3EE),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.apartment_rounded,
                    color: Color(0xFF146356),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    job.companyName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF426158),
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_outward_rounded,
                  size: 18,
                  color: Color(0xFF60776F),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              job.title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
                color: const Color(0xFF17332E),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              job.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(height: 1.45, color: Color(0xFF5B7069)),
            ),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F5F2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _formatDate(job.createdAt),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: const Color(0xFFE7F2ED),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Icon(
              icon,
              size: 34,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(height: 1.5, color: Color(0xFF61766E)),
          ),
          if (action != null) ...[const SizedBox(height: 22), action!],
        ],
      ),
    ),
  );
}

String _formatDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
