import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../auth/providers/auth_provider.dart';
import '../../tickets/providers/ticket_provider.dart';
import '../../tickets/widgets/ticket_card.dart';
import '../widgets/stat_card.dart';
import '../widgets/quick_action_card.dart';
import '../../../core/theme/app_colors.dart';

/// Dashboard screen with welcome, stats, recent tickets, and quick actions.
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(ticketProvider.notifier).fetchTickets());
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final ticketState = ref.watch(ticketProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    String userName = 'User';
    if (authState is AuthAuthenticated) {
      userName = authState.userName ?? 'User';
    }

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => ref.read(ticketProvider.notifier).fetchTickets(),
        child: CustomScrollView(
          slivers: [
            // ── Header ──
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 20,
                  left: 20,
                  right: 20,
                  bottom: 24,
                ),
                decoration: BoxDecoration(
                  gradient: isDark ? AppColors.darkGradient : AppColors.primaryGradient,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: Colors.white.withAlpha(50),
                          child: Text(
                            userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Welcome back,',
                                style: TextStyle(
                                  color: Colors.white.withAlpha(200),
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                userName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(30),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.notifications_outlined,
                              color: Colors.white),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ── Stats Grid ──
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 20, 12, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        'Overview',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            label: 'Total',
                            count: ticketState.tickets.length,
                            icon: Icons.confirmation_num_outlined,
                            color: AppColors.info,
                          ),
                        ),
                        Expanded(
                          child: StatCard(
                            label: 'Open',
                            count: ticketState.openCount,
                            icon: Icons.fiber_new_rounded,
                            color: AppColors.statusOpen,
                          ),
                        ),
                        Expanded(
                          child: StatCard(
                            label: 'Resolved',
                            count: ticketState.resolvedCount,
                            icon: Icons.check_circle_outline,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ── Quick Actions ──
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 20, 12, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        'Quick Actions',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: QuickActionCard(
                            icon: Icons.add_circle_outline,
                            label: 'New Ticket',
                            color: AppColors.primaryLight,
                            onTap: () => context.push('/tickets/create'),
                          ),
                        ),
                        Expanded(
                          child: QuickActionCard(
                            icon: Icons.chat_bubble_outline,
                            label: 'AI Chat',
                            color: AppColors.success,
                            onTap: () => context.go('/chat'),
                          ),
                        ),
                        Expanded(
                          child: QuickActionCard(
                            icon: Icons.list_alt,
                            label: 'All Tickets',
                            color: AppColors.warning,
                            onTap: () => context.go('/tickets'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ── Recent Tickets ──
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(4, 20, 4, 0),
              sliver: SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Tickets',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.go('/tickets'),
                        child: const Text('View All'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (ticketState.tickets.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      'No tickets yet. Create your first one!',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) {
                    final ticket = ticketState.tickets[i];
                    return TicketCard(
                      ticket: ticket,
                      onTap: () => context.push('/tickets/${ticket.id}', extra: ticket),
                    );
                  },
                  childCount: ticketState.tickets.length.clamp(0, 5),
                ),
              ),

            // Bottom spacing
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}
