import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/ticket_provider.dart';
import '../widgets/ticket_card.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/app_error_widget.dart';
import '../../../core/widgets/shimmer_loading.dart';

/// Main tickets list screen with search and pull-to-refresh.
class TicketsScreen extends ConsumerStatefulWidget {
  const TicketsScreen({super.key});

  @override
  ConsumerState<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends ConsumerState<TicketsScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Fetch tickets on first load
    Future.microtask(() => ref.read(ticketProvider.notifier).fetchTickets());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(ticketProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tickets'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (q) => ref.read(ticketProvider.notifier).searchTickets(q),
              decoration: InputDecoration(
                hintText: 'Search tickets...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 20),
                        onPressed: () {
                          _searchCtrl.clear();
                          ref.read(ticketProvider.notifier).searchTickets('');
                        },
                      )
                    : null,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ),
      ),
      body: _buildBody(state),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/tickets/create'),
        icon: const Icon(Icons.add),
        label: const Text('New Ticket'),
      ),
    );
  }

  Widget _buildBody(TicketState state) {
    if (state.isLoading && state.tickets.isEmpty) {
      return const ShimmerLoading();
    }

    if (state.error != null && state.tickets.isEmpty) {
      return AppErrorWidget(
        message: state.error!,
        onRetry: () => ref.read(ticketProvider.notifier).fetchTickets(),
      );
    }

    if (state.filteredTickets.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.confirmation_num_outlined,
        title: state.searchQuery.isNotEmpty
            ? 'No tickets found'
            : 'No tickets yet',
        subtitle: state.searchQuery.isNotEmpty
            ? 'Try a different search term'
            : 'Create your first support ticket',
        actionLabel: state.searchQuery.isEmpty ? 'Create Ticket' : null,
        onAction:
            state.searchQuery.isEmpty ? () => context.push('/tickets/create') : null,
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(ticketProvider.notifier).fetchTickets(),
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 88),
        itemCount: state.filteredTickets.length,
        itemBuilder: (_, i) {
          final ticket = state.filteredTickets[i];
          return TicketCard(
            ticket: ticket,
            onTap: () => context.push('/tickets/${ticket.id}', extra: ticket),
          );
        },
      ),
    );
  }
}
