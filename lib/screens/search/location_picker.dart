import 'package:material_ui/material_ui.dart';

import '../../data/mock_data.dart';
import '../../models/location.dart';
import '../../models/transport_type.dart';
import '../../utils/formatters.dart';

/// Şehir / durak seçimi için alttan açılan liste.
Future<Location?> showLocationPicker(
  BuildContext context, {
  required TransportType type,
  required String title,
  Location? exclude,
}) {
  return showModalBottomSheet<Location>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _LocationPicker(type: type, title: title, exclude: exclude),
  );
}

class _LocationPicker extends StatefulWidget {
  const _LocationPicker({
    required this.type,
    required this.title,
    this.exclude,
  });

  final TransportType type;
  final String title;
  final Location? exclude;

  @override
  State<_LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends State<_LocationPicker> {
  String _query = '';

  List<Location> get _results {
    final all =
        MockData.locationsFor(widget.type)
            .where((l) => l.city.name != widget.exclude?.city.name)
            .toList()
          ..sort((a, b) => a.city.name.compareTo(b.city.name));
    if (_query.isEmpty) return all;
    final q = normalizeForSearch(_query);
    return all.where((l) {
      final haystack = normalizeForSearch(
        '${l.city.name} ${l.name} ${l.code ?? ''}',
      );
      return haystack.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final results = _results;
    final color = widget.type.color;

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.78,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Text(
                widget.title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText:
                      'Şehir veya ${widget.type.stationNoun.toLowerCase()} ara',
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: results.isEmpty
                  ? Center(
                      child: Text(
                        'Sonuç bulunamadı',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: results.length,
                      itemBuilder: (context, i) {
                        final l = results[i];
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: color.withValues(alpha: 0.12),
                            child: Icon(
                              widget.type.icon,
                              color: color,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            l.city.name,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(l.name),
                          trailing: l.code == null
                              ? null
                              : Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    l.code!,
                                    style: TextStyle(
                                      color: color,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                          onTap: () => Navigator.pop(context, l),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
