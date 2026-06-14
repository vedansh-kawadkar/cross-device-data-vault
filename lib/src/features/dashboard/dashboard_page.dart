import 'package:flutter/material.dart';

import '../../domain/models/payment.dart';
import '../../domain/models/vault_snapshot.dart';
import '../../domain/repositories/vault_repository.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.repository});

  final VaultRepository repository;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<VaultSnapshot>(
      future: repository.loadSnapshot(),
      builder: (context, snapshot) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Data Vault'),
            actions: [
              IconButton(
                tooltip: 'Lock vault',
                onPressed: () {},
                icon: const Icon(Icons.lock_outline),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: switch (snapshot.connectionState) {
            ConnectionState.waiting => const Center(
              child: CircularProgressIndicator(),
            ),
            _ when snapshot.hasError => _ErrorState(error: snapshot.error),
            _ when snapshot.hasData => _Dashboard(snapshot: snapshot.data!),
            _ => const _EmptyState(),
          },
        );
      },
    );
  }
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({required this.snapshot});

  final VaultSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;

        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const _GlobalSearchBar(),
            const SizedBox(height: 20),
            _VaultCardsGrid(snapshot: snapshot, columns: wide ? 4 : 2),
            const SizedBox(height: 24),
            Flex(
              direction: wide ? Axis.horizontal : Axis.vertical,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: wide ? 3 : 0,
                  child: _UpcomingPayments(payments: snapshot.upcomingPayments),
                ),
                SizedBox(width: wide ? 24 : 0, height: wide ? 0 : 24),
                Expanded(
                  flex: wide ? 2 : 0,
                  child: _VaultStatus(snapshot: snapshot),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _GlobalSearchBar extends StatelessWidget {
  const _GlobalSearchBar();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return TextField(
      decoration: InputDecoration(
        hintText: 'Search passwords, notes, IDs, and payments',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: IconButton(
          tooltip: 'Voice search',
          onPressed: () {},
          icon: const Icon(Icons.mic_none),
        ),
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _VaultCardsGrid extends StatelessWidget {
  const _VaultCardsGrid({required this.snapshot, required this.columns});

  final VaultSnapshot snapshot;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final cards = [
      (
        'Passwords',
        '${snapshot.passwords.length} saved',
        'Manage credentials',
        Icons.key_outlined,
      ),
      (
        'Secure notes',
        '${snapshot.notes.length} saved',
        'Private text records',
        Icons.description_outlined,
      ),
      (
        'Important IDs',
        '${snapshot.identifiers.length} saved',
        'Policies, documents, IDs',
        Icons.badge_outlined,
      ),
      (
        'Payments',
        '${snapshot.payments.length} tracked',
        'Bills, EMIs, SIPs',
        Icons.event_available,
      ),
    ];

    return GridView.builder(
      itemCount: cards.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 136,
      ),
      itemBuilder: (context, index) {
        final (title, count, subtitle, icon) = cards[index];
        return _VaultCard(
          title: title,
          count: count,
          subtitle: subtitle,
          icon: icon,
        );
      },
    );
  }
}

class _VaultCard extends StatelessWidget {
  const _VaultCard({
    required this.title,
    required this.count,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String count;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, color: colorScheme.primary),
                const Spacer(),
                Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(count, style: textTheme.labelLarge),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _UpcomingPayments extends StatelessWidget {
  const _UpcomingPayments({required this.payments});

  final List<Payment> payments;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Upcoming payments',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (payments.isEmpty)
              const Text('No payment reminders yet.')
            else
              for (final payment in payments) _PaymentTile(payment: payment),
          ],
        ),
      ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({required this.payment});

  final Payment payment;

  @override
  Widget build(BuildContext context) {
    final dueDate =
        '${payment.nextDueDate.day.toString().padLeft(2, '0')}/${payment.nextDueDate.month.toString().padLeft(2, '0')}/${payment.nextDueDate.year}';

    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(payment.name),
      subtitle: Text('${payment.category.label} - ${payment.frequency.label}'),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text('INR ${payment.amount.toStringAsFixed(0)}'),
          Text(dueDate),
        ],
      ),
    );
  }
}

class _VaultStatus extends StatelessWidget {
  const _VaultStatus({required this.snapshot});

  final VaultSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Vault status', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            _StatusTile(
              icon: Icons.inventory_2_outlined,
              title: 'Total records',
              value: snapshot.totalEntries.toString(),
            ),
            _StatusTile(
              icon: Icons.sync,
              title: 'Manual sync',
              value: snapshot.lastSyncStatus,
            ),
            _StatusTile(
              icon: Icons.shield_outlined,
              title: 'Security',
              value: 'Local vault',
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusTile extends StatelessWidget {
  const _StatusTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(value),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('No vault data found.'));
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.error});

  final Object? error;

  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Unable to load vault: $error'));
  }
}
