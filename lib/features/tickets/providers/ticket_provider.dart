import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/services/storage_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../data/ticket_repository.dart';
import '../models/ticket_model.dart';

// ── Ticket State ───────────────────────────────────────────────────────

class TicketState {
  final List<TicketModel> tickets;
  final List<TicketModel> filteredTickets;
  final bool isLoading;
  final String? error;
  final String searchQuery;

  const TicketState({
    this.tickets = const [],
    this.filteredTickets = const [],
    this.isLoading = false,
    this.error,
    this.searchQuery = '',
  });

  TicketState copyWith({
    List<TicketModel>? tickets,
    List<TicketModel>? filteredTickets,
    bool? isLoading,
    String? error,
    String? searchQuery,
  }) {
    return TicketState(
      tickets: tickets ?? this.tickets,
      filteredTickets: filteredTickets ?? this.filteredTickets,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  /// Counts by status for dashboard stats.
  int get openCount => tickets.where((t) => t.status == TicketStatus.open).length;
  int get inProgressCount => tickets.where((t) => t.status == TicketStatus.inProgress).length;
  int get resolvedCount => tickets.where((t) => t.status == TicketStatus.resolved).length;
}

// ── Providers ──────────────────────────────────────────────────────────

final ticketRepositoryProvider = Provider<TicketRepository>((ref) {
  return TicketRepository(ref.read(dioClientProvider));
});

final ticketProvider = StateNotifierProvider<TicketNotifier, TicketState>((ref) {
  return TicketNotifier(ref);
});

// ── Notifier ───────────────────────────────────────────────────────────

class TicketNotifier extends StateNotifier<TicketState> {
  final Ref _ref;

  TicketNotifier(this._ref) : super(const TicketState());

  TicketRepository get _repo => _ref.read(ticketRepositoryProvider);
  StorageService get _storage => _ref.read(storageServiceProvider);

  /// Fetch all tickets from the API.
  Future<void> fetchTickets() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final email = await _storage.getUserEmail() ?? '';
      final tickets = await _repo.getTickets(email);
      state = state.copyWith(
        tickets: tickets,
        filteredTickets: _applySearch(tickets, state.searchQuery),
        isLoading: false,
      );
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Create a new ticket and prepend it to the list.
  Future<bool> createTicket(String title, String description) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final ticket = await _repo.createTicket(title, description);
      final updated = [ticket, ...state.tickets];
      state = state.copyWith(
        tickets: updated,
        filteredTickets: _applySearch(updated, state.searchQuery),
        isLoading: false,
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  /// Filter tickets by search query.
  void searchTickets(String query) {
    state = state.copyWith(
      searchQuery: query,
      filteredTickets: _applySearch(state.tickets, query),
    );
  }

  List<TicketModel> _applySearch(List<TicketModel> tickets, String query) {
    if (query.isEmpty) return tickets;
    final lower = query.toLowerCase();
    return tickets.where((t) {
      return t.title.toLowerCase().contains(lower) ||
          t.description.toLowerCase().contains(lower);
    }).toList();
  }
}
