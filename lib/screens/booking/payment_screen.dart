import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/mock_data.dart';
import '../../models/campaign.dart';
import '../../models/ticket.dart';
import '../../state/app_state.dart';
import '../../utils/formatters.dart';
import '../../widgets/common.dart';
import 'success_screen.dart';

/// Örnek ödeme ekranı. Gerçek bir ödeme alınmaz.
class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key, required this.draft});

  final BookingDraft draft;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _holder = TextEditingController();
  final _number = TextEditingController();
  final _expiry = TextEditingController();
  final _cvv = TextEditingController();
  final _promo = TextEditingController();

  Campaign? _campaign;
  String? _promoError;
  bool _acceptedTerms = false;

  BookingDraft get draft => widget.draft;

  double get _discount => _campaign?.discountFor(draft.subtotal) ?? 0;
  double get _total => draft.subtotal - _discount;

  @override
  void initState() {
    super.initState();
    for (final c in [_holder, _number, _expiry]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_holder, _number, _expiry, _cvv, _promo]) {
      c.dispose();
    }
    super.dispose();
  }

  void _applyPromo() {
    FocusScope.of(context).unfocus();
    final code = _promo.text.trim();
    final campaign = MockData.campaignByCode(code);
    setState(() {
      if (code.isEmpty) {
        _promoError = 'Bir indirim kodu girin';
        _campaign = null;
      } else if (campaign == null) {
        _promoError = 'Geçersiz indirim kodu';
        _campaign = null;
      } else if (campaign.onlyFor != null &&
          campaign.onlyFor != draft.trip.type) {
        _promoError =
            'Bu kod sadece ${campaign.onlyFor!.label.toLowerCase()} biletlerinde geçerli';
        _campaign = null;
      } else {
        _promoError = null;
        _campaign = campaign;
      }
    });
  }

  void _removePromo() {
    setState(() {
      _campaign = null;
      _promo.clear();
    });
  }

  void _fillDemo() {
    _holder.text = toUpperTr(draft.passengers.first.fullName);
    _number.text = '4242 4242 4242 4242';
    final nextYear = (DateTime.now().year + 2) % 100;
    _expiry.text = '12/${nextYear.toString().padLeft(2, '0')}';
    _cvv.text = '123';
    setState(() => _acceptedTerms = true);
    _formKey.currentState?.validate();
  }

  Future<void> _pay() async {
    FocusScope.of(context).unfocus();
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;
    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Devam etmek için mesafeli satış sözleşmesini onaylayın.',
          ),
        ),
      );
      return;
    }

    final appState = context.read<AppState>();
    final navigator = Navigator.of(context);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _ProcessingDialog(),
    );
    await Future<void>.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;

    final ticket = appState.purchase(draft, campaign: _campaign);
    navigator.pop(); // yükleniyor penceresini kapat
    navigator.pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => SuccessScreen(ticketId: ticket.id),
      ),
      (route) => route.isFirst,
    );
  }

  // ------------------------------------------------------------ doğrulama

  static String? _validateHolder(String? v) {
    final value = v?.trim() ?? '';
    if (value.length < 5 || !value.contains(' ')) {
      return 'Kart üzerindeki adı yazın';
    }
    return null;
  }

  static String? _validateNumber(String? v) {
    final digits = (v ?? '').replaceAll(' ', '');
    if (digits.length != 16) return 'Kart numarası 16 haneli olmalı';
    return null;
  }

  static String? _validateExpiry(String? v) {
    final parts = (v ?? '').split('/');
    if (parts.length != 2 || parts[1].length != 2) return 'AA/YY';
    final month = int.tryParse(parts[0]) ?? 0;
    final year = 2000 + (int.tryParse(parts[1]) ?? 0);
    if (month < 1 || month > 12) return 'Geçersiz ay';
    final now = DateTime.now();
    if (year < now.year || (year == now.year && month < now.month)) {
      return 'Süresi dolmuş';
    }
    return null;
  }

  static String? _validateCvv(String? v) =>
      (v ?? '').length == 3 ? null : '3 hane';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final trip = draft.trip;
    final color = trip.type.color;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ödeme'),
        actions: [
          TextButton.icon(
            onPressed: _fillDemo,
            icon: const Icon(Icons.credit_score_rounded, size: 18),
            label: const Text('Demo kart'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            const BookingSteps(current: 2),
            const SizedBox(height: 16),
            // ------------------------------------------------ sipariş özeti
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CarrierAvatar(carrier: trip.carrier, size: 36),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${trip.from.city.name} → ${trip.to.city.name}',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '${formatMediumDate(trip.departure)} · ${formatTime(trip.departure)} · ${trip.carrier.name}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (final p in draft.passengers)
                      InfoRow(
                        label: '${p.fullName} · Koltuk ${p.seatId}',
                        value: formatPrice(trip.price),
                      ),
                    if (_campaign != null)
                      InfoRow(
                        label:
                            'İndirim (${_campaign!.code} · %${_campaign!.percent})',
                        value: '-${formatPrice(_discount)}',
                        valueColor: Colors.green.shade700,
                      ),
                    const Divider(height: 20),
                    InfoRow(
                      label: 'Toplam',
                      value: formatPrice(_total),
                      emphasized: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            // ------------------------------------------------ indirim kodu
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _campaign != null
                    ? Row(
                        children: [
                          Icon(
                            Icons.local_offer_rounded,
                            color: Colors.green.shade700,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${_campaign!.code} uygulandı: ${formatPrice(_discount)} indirim',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Kodu kaldır',
                            onPressed: _removePromo,
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _promo,
                                  textCapitalization:
                                      TextCapitalization.characters,
                                  decoration: InputDecoration(
                                    labelText: 'İndirim kodu',
                                    hintText: 'Ör. SEYYAH10',
                                    prefixIcon: const Icon(
                                      Icons.local_offer_outlined,
                                    ),
                                    errorText: _promoError,
                                  ),
                                  onSubmitted: (_) => _applyPromo(),
                                ),
                              ),
                              const SizedBox(width: 10),
                              FilledButton.tonal(
                                onPressed: _applyPromo,
                                child: const Text('Uygula'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Bu bilette geçerli kodlar',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              for (final c in MockData.campaigns)
                                if (c.onlyFor == null || c.onlyFor == trip.type)
                                  ActionChip(
                                    avatar: Icon(
                                      c.icon,
                                      size: 16,
                                      color: c.color,
                                    ),
                                    label: Text('${c.code} · %${c.percent}'),
                                    onPressed: () {
                                      _promo.text = c.code;
                                      _applyPromo();
                                    },
                                  ),
                            ],
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 16),
            // ------------------------------------------------ kart
            _CardPreview(
              holder: _holder.text,
              number: _number.text,
              expiry: _expiry.text,
              color: color,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _holder,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Kart Üzerindeki İsim',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
              validator: _validateHolder,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _number,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                GroupedDigitsFormatter(const [4, 4, 4, 4]),
              ],
              decoration: const InputDecoration(
                labelText: 'Kart Numarası',
                hintText: '0000 0000 0000 0000',
                prefixIcon: Icon(Icons.credit_card_rounded),
              ),
              validator: _validateNumber,
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _expiry,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      GroupedDigitsFormatter(const [2, 2], separator: '/'),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Son Kullanma',
                      hintText: 'AA/YY',
                      prefixIcon: Icon(Icons.date_range_rounded),
                    ),
                    validator: _validateExpiry,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _cvv,
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    inputFormatters: [
                      GroupedDigitsFormatter(const [3]),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'CVV',
                      prefixIcon: Icon(Icons.lock_outline_rounded),
                    ),
                    validator: _validateCvv,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              value: _acceptedTerms,
              onChanged: (v) => setState(() => _acceptedTerms = v ?? false),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text(
                'Mesafeli satış sözleşmesini okudum, onaylıyorum.',
              ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer.withValues(
                  alpha: 0.6,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Bu bir demo uygulamadır. Kart bilgileri hiçbir yere gönderilmez ve gerçek ödeme alınmaz.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        color: color,
        title: formatPrice(_total),
        subtitle: _campaign == null
            ? '${draft.passengers.length} yolcu'
            : '${formatPrice(draft.subtotal)} yerine',
        buttonLabel: 'Ödemeyi Tamamla',
        onPressed: _pay,
      ),
    );
  }
}

/// Girilen bilgilerle canlı güncellenen kredi kartı görseli.
class _CardPreview extends StatelessWidget {
  const _CardPreview({
    required this.holder,
    required this.number,
    required this.expiry,
    required this.color,
  });

  final String holder;
  final String number;
  final String expiry;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final digits = number.replaceAll(' ', '').padRight(16, '•');
    final groups = [for (var i = 0; i < 16; i += 4) digits.substring(i, i + 4)];
    const mono = TextStyle(
      color: Colors.white,
      letterSpacing: 2,
      fontWeight: FontWeight.w600,
    );

    return AspectRatio(
      aspectRatio: 1.7,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF1E1B4B),
              Color.lerp(const Color(0xFF4338CA), color, 0.5)!,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.3),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Seyyah Pay',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.contactless_rounded,
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ],
            ),
            const Spacer(),
            Container(
              width: 42,
              height: 30,
              decoration: BoxDecoration(
                color: const Color(0xFFE0C068),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            const SizedBox(height: 14),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                groups.join('  '),
                style: mono.copyWith(fontSize: 20),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    holder.isEmpty ? 'AD SOYAD' : toUpperTr(holder),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: mono.copyWith(fontSize: 13, letterSpacing: 1),
                  ),
                ),
                Text(
                  expiry.isEmpty ? 'AA/YY' : expiry,
                  style: mono.copyWith(fontSize: 13),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProcessingDialog extends StatelessWidget {
  const _ProcessingDialog();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Dialog(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 20),
              Text(
                'Ödeme işleniyor…',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                'Lütfen bekleyin',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
