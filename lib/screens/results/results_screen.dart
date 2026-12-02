import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/search_query.dart';
import '../../models/trip.dart';
import '../../state/app_state.dart';
import '../../utils/formatters.dart';
import '../../widgets/common.dart';
import '../seats/seat_selection_screen.dart';
import 'trip_card.dart';

enum SortOption {
  recommended('Önerilen', Icons.auto_awesome_rounded),
  cheapest('En ucuz', Icons.savings_rounded),
  earliest('En erken', Icons.schedule_rounded),
  fastest('En kısa', Icons.bolt_rounded);

  const SortOption(this.label, this.icon);

  final String label;
  final IconData icon;
}

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key, required this.query});

  final SearchQuery query;

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  late SearchQuery _query = widget.query;
  SortOption _sort = SortOption.recommended;
  List<Trip>? _trips;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final id = ++_requestId;
    final repo = context.read<AppState>().repository;
    final trips = await repo.search(_query);
    if (!mounted || id != _requestId) return;
    final now = DateTime.now();
    final limit = now.add(const Duration(minutes: 30));
    setState(
      () => _trips = trips.where((t) => t.departure.isAfter(limit)).toList(),
    );
  }

  void _changeDate(DateTime date) {
    if (isSameDay(date, _query.date)) return;
    setState(() {
      _query = _query.copyWith(date: date);
      _trips = null;
    });
    _load();
  }

  List<Trip> _sorted(List<Trip> trips) {
    final list = [...trips];
    switch (_sort) {
      case SortOption.recommended:
        // Puan ve fiyatın karışımı; dolu seferler sona.
        double score(Trip t) =>
            t.price / 100 -
            t.carrier.rating * 3 +
            (t.hasRoomFor(_query.passengers) ? 0 : 1000);
        list.sort((a, b) => score(a).compareTo(score(b)));
      case SortOption.cheapest:
        list.sort((a, b) => a.price.compareTo(b.price));
      case SortOption.earliest:
        list.sort((a, b) => a.departure.compareTo(b.departure));
      case SortOption.fastest:
        list.sort((a, b) => a.duration.compareTo(b.duration));
    }
    return list;
  }

  void _openTrip(Trip trip) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SeatSelectionScreen(trip: trip, query: _query),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final q = _query;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(
                  child: Text(
                    q.from.city.name,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: q.type.color,
                  ),
                ),
                Flexible(
                  child: Text(q.to.city.name, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
            Text(
              '${q.type.label} · ${formatMediumDate(q.date)} · ${q.passengers} yolcu',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          _DateStrip(
            selected: q.date,
            color: q.type.color,
            onSelected: _changeDate,
          ),
          SizedBox(
            height: 52,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              scrollDirection: Axis.horizontal,
              children: [
                for (final option in SortOption.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      avatar: Icon(option.icon, size: 16),
                      label: Text(option.label),
                      selected: _sort == option,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _sort = option),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _buildBody(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final trips = _trips;
    if (trips == null) {
      return ListView.separated(
        key: const ValueKey('loading'),
        padding: const EdgeInsets.all(16),
        itemCount: 4,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, _) => const _SkeletonCard(),
      );
    }
    if (trips.isEmpty) {
      return EmptyState(
        key: const ValueKey('empty'),
        icon: Icons.event_busy_rounded,
        title: 'Bu tarihte sefer kalmadı',
        message: 'Seçtiğin gün için uygun sefer bulunamadı. Başka bir tarihe göz atabilirsin.',
        action: FilledButton.tonalIcon(
          onPressed: () =>
              _changeDate(_query.date.add(const Duration(days: 1))),
          icon: const Icon(Icons.arrow_forward_rounded),
          label: const Text('Sonraki güne bak'),
        ),
      );
    }

    final sorted = _sorted(trips);
    final cheapest = trips.reduce((a, b) => a.price <= b.price ? a : b);
    final fastest = trips.reduce((a, b) => a.duration <= b.duration ? a : b);

    return ListView.separated(
      key: ValueKey('list-${_query.date}-$_sort'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: sorted.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              '${trips.length} sefer bulundu',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          );
        }
        final trip = sorted[i - 1];
        return TripCard(
          trip: trip,
          passengers: _query.passengers,
          badge: identical(trip, cheapest)
              ? 'En ucuz'
              : identical(trip, fastest)
              ? 'En hızlı'
              : null,
          onTap: () => _openTrip(trip),
        );
      },
    );
  }
}

class _DateStrip extends StatefulWidget {
  const _DateStrip({
    required this.selected,
    required this.color,
    required this.onSelected,
  });

  final DateTime selected;
  final Color color;
  final ValueChanged<DateTime> onSelected;

  @override
  State<_DateStrip> createState() => _DateStripState();
}

class _DateStripState extends State<_DateStrip> {
  static const _itemWidth = 58.0;
  static const _spacing = 8.0;
  late final ScrollController _controller;
  final _today = dateOnly(DateTime.now());

  @override
  void initState() {
    super.initState();
    final index = dateOnly(widget.selected).difference(_today).inDays;
    _controller = ScrollController(
      initialScrollOffset: (index - 2).clamp(0, 60) * (_itemWidth + _spacing),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 70,
      child: ListView.separated(
        controller: _controller,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: 60,
        separatorBuilder: (_, _) => const SizedBox(width: _spacing),
        itemBuilder: (context, i) {
          final date = _today.add(Duration(days: i));
          final selected = isSameDay(date, widget.selected);
          final fg = selected ? Colors.white : theme.colorScheme.onSurface;
          return GestureDetector(
            onTap: () => widget.onSelected(date),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: _itemWidth,
              decoration: BoxDecoration(
                color: selected ? widget.color : theme.cardTheme.color,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    i == 0 ? 'Bugün' : formatWeekday(date),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: fg.withValues(alpha: 0.8),
                    ),
                  ),
                  Text(
                    '${date.day}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    formatShortDate(date).split(' ').last,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: fg.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Yükleme sırasında gösterilen yanıp sönen iskelet kart.
class _SkeletonCard extends StatefulWidget {
  const _SkeletonCard();

  @override
  State<_SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<_SkeletonCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.surfaceContainerHighest;
    Widget box(double w, double h) => Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: base,
        borderRadius: BorderRadius.circular(8),
      ),
    );
    return FadeTransition(
      opacity: Tween(begin: 0.45, end: 1.0).animate(_controller),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  box(40, 40),
                  const SizedBox(width: 12),
                  box(140, 16),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [box(70, 26), box(90, 12), box(70, 26)],
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [box(110, 14), box(80, 24)],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
