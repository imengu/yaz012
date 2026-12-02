import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/ticket.dart';
import '../../state/app_state.dart';
import '../../utils/formatters.dart';
import '../../widgets/common.dart';
import 'ticket_detail_screen.dart';

class MyTicketsScreen extends StatelessWidget {
  const MyTicketsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final upcoming = state.upcomingTickets;
    final past = state.pastTickets;
    final cancelled = state.cancelledTickets;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Biletlerim'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Yaklaşan (${upcoming.length})'),
              Tab(text: 'Geçmiş (${past.length})'),
              Tab(text: 'İptal (${cancelled.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _TicketList(
              tickets: upcoming,
              emptyTitle: 'Yaklaşan yolculuğun yok',
              emptyMessage: 'Yeni bir rota keşfet, biletin burada görünsün.',
              showSearchAction: true,
            ),
            _TicketList(
              tickets: past,
              emptyTitle: 'Geçmiş yolculuk yok',
              emptyMessage: 'Tamamlanan yolculukların burada listelenir.',
            ),
            _TicketList(
              tickets: cancelled,
              emptyTitle: 'İptal edilen bilet yok',
              emptyMessage: 'İptal ettiğin biletler burada görünür.',
            ),
          ],
        ),
      ),
    );
  }
}

class _TicketList extends StatelessWidget {
  const _TicketList({
    required this.tickets,
    required this.emptyTitle,
    required this.emptyMessage,
    this.showSearchAction = false,
  });

  final List<Ticket> tickets;
  final String emptyTitle;
  final String emptyMessage;
  final bool showSearchAction;

  @override
  Widget build(BuildContext context) {
    if (tickets.isEmpty) {
      return EmptyState(
        icon: Icons.confirmation_number_outlined,
        title: emptyTitle,
        message: emptyMessage,
        action: showSearchAction
            ? FilledButton.icon(
                onPressed: () => context.read<AppState>().setTab(0),
                icon: const Icon(Icons.search_rounded),
                label: const Text('Bilet Ara'),
              )
            : null,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: tickets.length,
      separatorBuilder: (_, _) => const SizedBox(height: 14),
      itemBuilder: (context, i) => TicketListCard(ticket: tickets[i]),
    );
  }
}

class TicketListCard extends StatelessWidget {
  const TicketListCard({super.key, required this.ticket});

  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final trip = ticket.trip;
    final color = trip.type.color;
    final muted = ticket.isCancelled || ticket.isPast();

    return Opacity(
      opacity: muted ? 0.75 : 1,
      child: Card(
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => TicketDetailScreen(ticketId: ticket.id),
            ),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(trip.type.icon, color: color, size: 20),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                trip.carrier.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                formatLongDate(trip.departure),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'PNR',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              ticket.pnr,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.5,
                                color: color,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TripTimeline(trip: trip),
                  ],
                ),
              ),
              const TicketDivider(),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                child: Row(
                  children: [
                    Icon(
                      Icons.event_seat_rounded,
                      size: 18,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Koltuk ${ticket.seatSummary} · ${ticket.passengers.length} yolcu',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (ticket.isCancelled)
                      Text(
                        'İPTAL',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.error,
                          fontWeight: FontWeight.w900,
                        ),
                      )
                    else
                      Text(
                        formatPrice(ticket.total),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
