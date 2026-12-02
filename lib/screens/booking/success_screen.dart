import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../utils/formatters.dart';
import '../../widgets/common.dart';
import '../tickets/ticket_detail_screen.dart';

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key, required this.ticketId});

  final String ticketId;

  void _goHome(BuildContext context, {required int tab}) {
    context.read<AppState>().setTab(tab);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ticket = context.watch<AppState>().ticketById(ticketId);
    if (ticket == null) return const Scaffold();
    final trip = ticket.trip;
    final color = trip.type.color;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'Kapat',
            onPressed: () => _goHome(context, tab: 0),
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        children: [
          Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 700),
              curve: Curves.elasticOut,
              builder: (context, value, child) =>
                  Transform.scale(scale: value, child: child),
              child: Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  color: Colors.green.shade600,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withValues(alpha: 0.35),
                      blurRadius: 30,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 64,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Biletin hazır!',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Ödemen alındı. Bilet bilgileri ${ticket.email} adresine gönderildi (demo).',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
                  child: Column(
                    children: [
                      Text(
                        'PNR KODU',
                        style: theme.textTheme.labelMedium?.copyWith(
                          letterSpacing: 2,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () async {
                          await Clipboard.setData(
                            ClipboardData(text: ticket.pnr),
                          );
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('PNR kodu kopyalandı'),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                ticket.pnr,
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 4,
                                  color: color,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(Icons.copy_rounded, size: 18, color: color),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const TicketDivider(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 18),
                  child: Column(
                    children: [
                      TripTimeline(trip: trip),
                      const SizedBox(height: 14),
                      InfoRow(
                        label: 'Tarih',
                        value: formatMediumDate(trip.departure),
                      ),
                      InfoRow(label: 'Firma', value: trip.carrier.name),
                      InfoRow(label: 'Koltuk', value: ticket.seatSummary),
                      InfoRow(
                        label: 'Ödenen',
                        value: formatPrice(ticket.total),
                        emphasized: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: color,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => TicketDetailScreen(ticketId: ticket.id),
              ),
            ),
            icon: const Icon(Icons.qr_code_2_rounded),
            label: const Text('Bileti Görüntüle'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _goHome(context, tab: 1),
            icon: const Icon(Icons.confirmation_number_outlined),
            label: const Text('Biletlerime Git'),
          ),
        ],
      ),
    );
  }
}
