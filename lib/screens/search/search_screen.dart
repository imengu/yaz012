import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/mock_data.dart';
import '../../models/campaign.dart';
import '../../models/location.dart';
import '../../models/search_query.dart';
import '../../models/transport_type.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/common.dart';
import '../results/results_screen.dart';
import 'location_picker.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  TransportType _type = TransportType.bus;
  late Location _from;
  late Location _to;
  DateTime _date = dateOnly(DateTime.now());
  int _passengers = 1;
  double _swapTurns = 0;
  bool _scrolled = false;
  final _priceCache = <String, double>{};

  bool _onScroll(ScrollNotification n) {
    final scrolled = n.metrics.pixels > 40;
    if (n.depth == 0 && scrolled != _scrolled) {
      setState(() => _scrolled = scrolled);
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    _applyDefaultRoute(_type);
  }

  void _applyDefaultRoute(TransportType type) {
    final (fromId, toId) = MockData.defaultRoutes[type]!;
    _from = MockData.locationById(fromId);
    _to = MockData.locationById(toId);
  }

  void _selectType(TransportType type) {
    if (type == _type) return;
    setState(() {
      final from = MockData.locationInCity(type, _from.city.name);
      final to = MockData.locationInCity(type, _to.city.name);
      _type = type;
      if (from != null && to != null && from.city.name != to.city.name) {
        _from = from;
        _to = to;
      } else {
        _applyDefaultRoute(type);
      }
    });
  }

  Future<void> _pickFrom() async {
    final picked = await showLocationPicker(
      context,
      type: _type,
      title: 'Nereden?',
      exclude: _to,
    );
    if (picked != null) setState(() => _from = picked);
  }

  Future<void> _pickTo() async {
    final picked = await showLocationPicker(
      context,
      type: _type,
      title: 'Nereye?',
      exclude: _from,
    );
    if (picked != null) setState(() => _to = picked);
  }

  void _swap() {
    setState(() {
      final temp = _from;
      _from = _to;
      _to = temp;
      _swapTurns += 0.5;
    });
  }

  Future<void> _pickDate() async {
    final today = dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: today,
      lastDate: today.add(const Duration(days: 90)),
      helpText: 'Gidiş tarihi seçin',
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _search({Location? from, Location? to}) {
    final query = SearchQuery(
      type: _type,
      from: from ?? _from,
      to: to ?? _to,
      date: _date,
      passengers: _passengers,
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ResultsScreen(query: query)),
    );
  }

  double _cheapest(Location from, Location to) {
    final key = '${from.id}-${to.id}';
    return _priceCache.putIfAbsent(key, () {
      final repo = context.read<AppState>().repository;
      final tomorrow = dateOnly(DateTime.now()).add(const Duration(days: 1));
      return repo.cheapestPrice(
        SearchQuery(type: _type, from: from, to: to, date: tomorrow),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final top = MediaQuery.paddingOf(context).top;
    final dark = theme.brightness == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _scrolled && !dark
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      child: Stack(
        children: [
          NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Stack(
                    children: [
                      _HeaderBackground(type: _type, height: 270 + top),
                      Padding(
                        padding: EdgeInsets.fromLTRB(16, top + 12, 16, 0),
                        child: Column(
                          children: [
                            const _Greeting(),
                            const SizedBox(height: 20),
                            _buildSearchCard(context),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SectionHeader('Popüler Rotalar'),
                ),
                SliverToBoxAdapter(child: _buildPopularRoutes(context)),
                const SliverToBoxAdapter(child: SectionHeader('Kampanyalar')),
                SliverToBoxAdapter(child: _buildCampaigns(context)),
                const SliverToBoxAdapter(child: SizedBox(height: 28)),
              ],
            ),
          ),
          // Kaydırınca durum çubuğunun okunabilir kalması için arka plan.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: top,
                color: _scrolled
                    ? theme.scaffoldBackgroundColor.withValues(alpha: 0.96)
                    : Colors.transparent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchCard(BuildContext context) {
    final theme = Theme.of(context);
    final color = _type.color;
    final today = dateOnly(DateTime.now());
    final tomorrow = today.add(const Duration(days: 1));

    return Card(
      elevation: 8,
      shadowColor: Colors.black26,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TransportSelector(selected: _type, onChanged: _selectType),
            const SizedBox(height: 12),
            Stack(
              children: [
                Column(
                  children: [
                    _FieldTile(
                      icon: Icons.trip_origin_rounded,
                      color: color,
                      label: 'Nereden',
                      title: _from.city.name,
                      subtitle: _from.code == null
                          ? _from.name
                          : '${_from.code} · ${_from.name}',
                      onTap: _pickFrom,
                    ),
                    const Divider(height: 1, indent: 56, endIndent: 64),
                    _FieldTile(
                      icon: Icons.location_on_rounded,
                      color: color,
                      label: 'Nereye',
                      title: _to.city.name,
                      subtitle: _to.code == null
                          ? _to.name
                          : '${_to.code} · ${_to.name}',
                      onTap: _pickTo,
                    ),
                  ],
                ),
                Positioned(
                  right: 4,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: AnimatedRotation(
                      turns: _swapTurns,
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOutBack,
                      child: IconButton.filledTonal(
                        tooltip: 'Yer değiştir',
                        onPressed: _swap,
                        icon: const Icon(Icons.swap_vert_rounded),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 1, indent: 56),
            _FieldTile(
              icon: Icons.calendar_month_rounded,
              color: color,
              label: 'Gidiş Tarihi',
              title: formatRelativeDay(_date),
              subtitle: formatMediumDate(_date),
              onTap: _pickDate,
              trailing: Wrap(
                spacing: 6,
                children: [
                  _DateChip(
                    label: 'Bugün',
                    selected: isSameDay(_date, today),
                    onTap: () => setState(() => _date = today),
                  ),
                  _DateChip(
                    label: 'Yarın',
                    selected: isSameDay(_date, tomorrow),
                    onTap: () => setState(() => _date = tomorrow),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, indent: 56),
            _FieldTile(
              icon: Icons.people_alt_rounded,
              color: color,
              label: 'Yolcu',
              title: '$_passengers Yolcu',
              subtitle: 'En fazla ${TransportType.maxPassengers} kişi',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton.outlined(
                    tooltip: 'Yolcu azalt',
                    onPressed: _passengers > 1
                        ? () => setState(() => _passengers--)
                        : null,
                    icon: const Icon(Icons.remove_rounded),
                  ),
                  SizedBox(
                    width: 28,
                    child: Text(
                      '$_passengers',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton.outlined(
                    tooltip: 'Yolcu ekle',
                    onPressed: _passengers < TransportType.maxPassengers
                        ? () => setState(() => _passengers++)
                        : null,
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
              ),
              onPressed: _search,
              icon: const Icon(Icons.search_rounded),
              label: Text('${_type.label} Seferi Ara'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPopularRoutes(BuildContext context) {
    final theme = Theme.of(context);
    final routes = MockData.popularRoutes[_type]!;
    return SizedBox(
      height: 108,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: routes.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final from = MockData.locationById(routes[i].$1);
          final to = MockData.locationById(routes[i].$2);
          final price = _cheapest(from, to);
          return SizedBox(
            width: 196,
            child: Card(
              child: InkWell(
                onTap: () {
                  setState(() {
                    _from = from;
                    _to = to;
                  });
                  _search(from: from, to: to);
                },
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(_type.icon, size: 18, color: _type.color),
                          const SizedBox(width: 6),
                          Text(
                            _type.label,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: _type.color,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        '${from.city.name} → ${to.city.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: formatPrice(price),
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const TextSpan(text: "'den başlayan"),
                          ],
                        ),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCampaigns(BuildContext context) {
    return SizedBox(
      height: 150,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: MockData.campaigns.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, i) =>
            _CampaignCard(campaign: MockData.campaigns[i]),
      ),
    );
  }
}

class _HeaderBackground extends StatelessWidget {
  const _HeaderBackground({required this.type, required this.height});

  final TransportType type;
  final double height;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOut,
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF1E1B4B),
            Color.lerp(AppTheme.seed, type.color, 0.55)!,
          ],
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            right: -30,
            top: MediaQuery.paddingOf(context).top + 20,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              child: Icon(
                type.icon,
                key: ValueKey(type),
                size: 170,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final firstName = MockData.userName.split(' ').first;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Merhaba, $firstName',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Nereye gidiyoruz?',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Bildirimler',
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Yeni bildiriminiz yok.')),
          ),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white.withValues(alpha: 0.15),
            foregroundColor: Colors.white,
          ),
          icon: const Icon(Icons.notifications_none_rounded),
        ),
      ],
    );
  }
}

class _TransportSelector extends StatelessWidget {
  const _TransportSelector({required this.selected, required this.onChanged});

  final TransportType selected;
  final ValueChanged<TransportType> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (final type in TransportType.values)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Semantics(
                selected: type == selected,
                button: true,
                label: type.label,
                child: GestureDetector(
                  onTap: () => onChanged(type),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: type == selected
                          ? type.color
                          : scheme.surfaceContainerHighest.withValues(
                              alpha: 0.6,
                            ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          type.icon,
                          color: type == selected
                              ? Colors.white
                              : scheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          type.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: type == selected
                                ? Colors.white
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _FieldTile extends StatelessWidget {
  const _FieldTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  const _DateChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
    );
  }
}

class _CampaignCard extends StatelessWidget {
  const _CampaignCard({required this.campaign});

  final Campaign campaign;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 280,
      child: Material(
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                campaign.color,
                Color.lerp(campaign.color, Colors.black, 0.35)!,
              ],
            ),
          ),
          child: InkWell(
            onTap: () async {
              await Clipboard.setData(ClipboardData(text: campaign.code));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '${campaign.code} kodu kopyalandı. Ödeme adımında kullanabilirsin.',
                  ),
                ),
              );
            },
            child: Stack(
              children: [
                Positioned(
                  right: -16,
                  bottom: -16,
                  child: Icon(
                    campaign.icon,
                    size: 110,
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        campaign.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        campaign.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              campaign.code,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.copy_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
