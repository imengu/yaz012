import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../models/ticket.dart';
import '../../state/app_state.dart';
import '../../utils/formatters.dart';
import '../../widgets/common.dart';

class TicketDetailScreen extends StatelessWidget {
  const TicketDetailScreen({super.key, required this.ticketId});

  final String ticketId;

  Future<void> _confirmCancel(BuildContext context, Ticket ticket) async {
    final refund = ticket.total * 0.9;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded),
        title: const Text('Bileti iptal et?'),
        content: Text(
          '${ticket.pnr} kodlu bilet iptal edilecek. '
          '%10 kesinti ile ${formatPrice(refund)} kartına iade edilir (demo).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              minimumSize: const Size(64, 44),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('İptal Et'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    context.read<AppState>().cancelTicket(ticket.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Bilet iptal edildi. ${formatPrice(refund)} iade edilecek.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ticket = context.watch<AppState>().ticketById(ticketId);
    if (ticket == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Bilet bulunamadı')),
      );
    }

    final theme = Theme.of(context);
    final trip = ticket.trip;
    final color = trip.type.color;
    final past = ticket.isPast();
    final canCancel = !ticket.isCancelled && !past;

    final (statusLabel, statusColor) = ticket.isCancelled
        ? ('İptal edildi', theme.colorScheme.error)
        : past
        ? ('Tamamlandı', theme.colorScheme.outline)
        : ('Aktif', Colors.green.shade600);

    return Scaffold(
      appBar: AppBar(title: const Text('Bilet Detayı')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Renkli üst şerit
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color, Color.lerp(color, Colors.black, 0.3)!],
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(trip.type.icon, color: Colors.white),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              trip.carrier.name,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '${trip.code} · ${trip.vehicleInfo}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          statusLabel,
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
                  child: Column(
                    children: [
                      TripTimeline(trip: trip, large: true),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _Field(
                            label: 'Tarih',
                            value: formatMediumDate(trip.departure),
                          ),
                          _Field(
                            label: 'Süre',
                            value: formatDuration(trip.duration),
                          ),
                          _Field(
                            label: 'PNR',
                            value: ticket.pnr,
                            alignEnd: true,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const TicketDivider(height: 28),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Yolcular',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      for (final p in ticket.passengers)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Icon(
                                p.gender?.icon ?? Icons.person_rounded,
                                size: 20,
                                color:
                                    p.gender?.color ??
                                    theme.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  p.fullName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'Koltuk ${p.seatId}',
                                  style: TextStyle(
                                    color: color,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const TicketDivider(height: 28),
                Center(
                  child: Opacity(
                    opacity: ticket.isCancelled ? 0.25 : 1,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: QrImageView(
                        data:
                            'SEYYAH|${ticket.pnr}|${trip.code}|${ticket.seatSummary}',
                        size: 170,
                        padding: EdgeInsets.zero,
                        eyeStyle: const QrEyeStyle(
                          eyeShape: QrEyeShape.square,
                          color: Color(0xFF1E1B4B),
                        ),
                        dataModuleStyle: const QrDataModuleStyle(
                          dataModuleShape: QrDataModuleShape.square,
                          color: Color(0xFF1E1B4B),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  ticket.isCancelled
                      ? 'Bu bilet iptal edildi'
                      : 'Biniş sırasında bu kodu okutun',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 18),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  InfoRow(
                    label: 'Bilet tutarı',
                    value: formatPrice(ticket.subtotal),
                  ),
                  if (ticket.discount > 0)
                    InfoRow(
                      label: 'İndirim (${ticket.promoCode})',
                      value: '-${formatPrice(ticket.discount)}',
                      valueColor: Colors.green.shade700,
                    ),
                  InfoRow(
                    label: 'Ödenen',
                    value: formatPrice(ticket.total),
                    emphasized: true,
                  ),
                  const Divider(height: 20),
                  InfoRow(label: 'E-posta', value: ticket.email),
                  InfoRow(label: 'Telefon', value: '+90 ${ticket.phone}'),
                  InfoRow(
                    label: 'Satın alma',
                    value:
                        '${formatShortDate(ticket.purchasedAt)} ${formatTime(ticket.purchasedAt)}',
                  ),
                ],
              ),
            ),
          ),
          if (canCancel) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
                side: BorderSide(color: theme.colorScheme.error),
              ),
              onPressed: () => _confirmCancel(context, ticket),
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('Bileti İptal Et'),
            ),
          ],
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: alignEnd
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
