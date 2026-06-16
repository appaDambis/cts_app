import '../../../core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Status values for a support ticket.
enum TicketStatus {
  open,
  inProgress,
  resolved,
  closed;

  /// Parse from API string (e.g. "OPEN", "IN_PROGRESS").
  static TicketStatus fromString(String value) {
    switch (value.toUpperCase()) {
      case 'IN_PROGRESS':
        return TicketStatus.inProgress;
      case 'RESOLVED':
        return TicketStatus.resolved;
      case 'CLOSED':
        return TicketStatus.closed;
      case 'OPEN':
      default:
        return TicketStatus.open;
    }
  }

  String get apiValue {
    switch (this) {
      case TicketStatus.open:
        return 'OPEN';
      case TicketStatus.inProgress:
        return 'IN_PROGRESS';
      case TicketStatus.resolved:
        return 'RESOLVED';
      case TicketStatus.closed:
        return 'CLOSED';
    }
  }

  String get label {
    switch (this) {
      case TicketStatus.open:
        return 'Open';
      case TicketStatus.inProgress:
        return 'In Progress';
      case TicketStatus.resolved:
        return 'Resolved';
      case TicketStatus.closed:
        return 'Closed';
    }
  }

  Color get color {
    switch (this) {
      case TicketStatus.open:
        return AppColors.statusOpen;
      case TicketStatus.inProgress:
        return AppColors.statusInProgress;
      case TicketStatus.resolved:
        return AppColors.statusResolved;
      case TicketStatus.closed:
        return AppColors.statusClosed;
    }
  }

  IconData get icon {
    switch (this) {
      case TicketStatus.open:
        return Icons.fiber_new_rounded;
      case TicketStatus.inProgress:
        return Icons.hourglass_top_rounded;
      case TicketStatus.resolved:
        return Icons.check_circle_outline;
      case TicketStatus.closed:
        return Icons.archive_outlined;
    }
  }
}

/// Ticket data model matching the Spring Boot API response.
class TicketModel {
  final int? id;
  final String title;
  final String description;
  final TicketStatus status;
  final String createdAt;

  TicketModel({
    this.id,
    required this.title,
    required this.description,
    this.status = TicketStatus.open,
    required this.createdAt,
  });

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    return TicketModel(
      id: json['id'] as int?,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      status: TicketStatus.fromString(json['status'] as String? ?? 'OPEN'),
      createdAt: json['createdAt'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
      };
}
