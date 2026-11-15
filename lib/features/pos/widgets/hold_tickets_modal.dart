import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/action_button.dart';
import '../providers/pos_providers.dart';

class HoldTicketsModal extends ConsumerWidget {
  const HoldTicketsModal({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final holdTicketsAsync = ref.watch(holdTicketsProvider);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680, maxHeight: 600),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.pause_circle_filled, color: colors.warning, size: 28),
                      const SizedBox(width: 12),
                      Text(
                        'Held Sales Tickets',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Content
              Expanded(
                child: holdTicketsAsync.when(
                  data: (tickets) {
                    if (tickets.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inbox_outlined, size: 56, color: colors.subtext),
                            const SizedBox(height: 12),
                            Text(
                              'No held tickets at this moment',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: colors.subtext,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.separated(
                      itemCount: tickets.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final ticket = tickets[index];

                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: colors.cardBorder),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: colors.warning.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(Icons.receipt_long, color: colors.warning, size: 24),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          ticket.ticketNumber,
                                          style: theme.textTheme.titleSmall?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '•  ${ticket.customer.name}',
                                          style: theme.textTheme.bodyMedium?.copyWith(
                                            color: colors.subtext,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${ticket.totalItemCount} items • Held at ${Formatters.shortDateTime(ticket.createdAt)}',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: colors.subtext,
                                      ),
                                    ),
                                    if (ticket.note.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        'Note: "${ticket.note}"',
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    Formatters.currency(ticket.totalAmount),
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: colors.priceColor,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: Icon(Icons.delete_outline, color: colors.danger, size: 20),
                                        onPressed: () {
                                          ref
                                              .read(holdTicketsProvider.notifier)
                                              .removeTicket(ticket.id);
                                        },
                                      ),
                                      const SizedBox(width: 4),
                                      ActionButton(
                                        label: 'Recall Ticket',
                                        height: 42,
                                        onPressed: () async {
                                          await ref
                                              .read(holdTicketsProvider.notifier)
                                              .recallTicket(ticket);
                                          if (context.mounted) {
                                            Navigator.of(context).pop();
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('Error loading held tickets: $e')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
