import 'package:material_ui/material_ui.dart';

import '../../data/mock_data.dart';
import '../../models/ticket.dart';
import '../../utils/formatters.dart';
import '../../widgets/common.dart';
import 'payment_screen.dart';

/// Yolcu ve iletişim bilgilerinin girildiği ekran.
class PassengerScreen extends StatefulWidget {
  const PassengerScreen({super.key, required this.draft});

  final BookingDraft draft;

  @override
  State<PassengerScreen> createState() => _PassengerScreenState();
}

class _PassengerScreenState extends State<PassengerScreen> {
  final _formKey = GlobalKey<FormState>();
  late final List<TextEditingController> _names;
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _phoneFormatter = GroupedDigitsFormatter(const [3, 3, 2, 2]);

  BookingDraft get draft => widget.draft;

  @override
  void initState() {
    super.initState();
    _names = [for (final _ in draft.seats) TextEditingController()];
  }

  @override
  void dispose() {
    for (final c in _names) {
      c.dispose();
    }
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _fillDemo() {
    setState(() {
      for (var i = 0; i < _names.length; i++) {
        _names[i].text = MockData.demoNames[i % MockData.demoNames.length];
      }
      _email.text = MockData.userEmail;
      _phone.text = MockData.userPhone;
    });
    _formKey.currentState?.validate();
  }

  void _continue() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen eksik veya hatalı alanları düzeltin.'),
        ),
      );
      return;
    }
    draft
      ..passengers = [
        for (var i = 0; i < draft.seats.length; i++)
          Passenger(
            fullName: _names[i].text.trim(),
            seatId: draft.seats[i],
            gender: draft.genders[draft.seats[i]],
          ),
      ]
      ..email = _email.text.trim()
      ..phone = _phone.text.trim();

    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => PaymentScreen(draft: draft)),
    );
  }

  static String? _validateName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Ad soyad gerekli';
    if (v.split(RegExp(r'\s+')).length < 2) {
      return 'Ad ve soyadı birlikte yazın';
    }
    if (RegExp(r'\d').hasMatch(v)) return 'İsim rakam içeremez';
    return null;
  }

  static String? _validateEmail(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'E-posta gerekli';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v)) {
      return 'Geçerli bir e-posta girin';
    }
    return null;
  }

  static String? _validatePhone(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return 'Telefon gerekli';
    if (digits.length != 10 || !digits.startsWith('5')) {
      return '5XX XXX XX XX biçiminde girin';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = draft.trip.type.color;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Yolcu Bilgileri'),
        actions: [
          TextButton.icon(
            onPressed: _fillDemo,
            icon: const Icon(Icons.auto_fix_high_rounded, size: 18),
            label: const Text('Demo doldur'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            const BookingSteps(current: 1),
            const SizedBox(height: 16),
            for (var i = 0; i < draft.seats.length; i++) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: color.withValues(alpha: 0.12),
                            child: Text(
                              '${i + 1}',
                              style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${i + 1}. Yolcu',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Chip(
                            avatar: Icon(
                              Icons.event_seat_rounded,
                              size: 16,
                              color: color,
                            ),
                            label: Text('Koltuk ${draft.seats[i]}'),
                            visualDensity: VisualDensity.compact,
                          ),
                          if (draft.genders[draft.seats[i]] case final g?) ...[
                            const SizedBox(width: 6),
                            Icon(g.icon, color: g.color),
                          ],
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _names[i],
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        decoration: const InputDecoration(
                          labelText: 'Ad Soyad',
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                        validator: _validateName,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'İletişim Bilgileri',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Bilet ve PNR kodu bu adrese gönderilir (demo).',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autocorrect: false,
                      decoration: const InputDecoration(
                        labelText: 'E-posta',
                        prefixIcon: Icon(Icons.alternate_email_rounded),
                      ),
                      validator: _validateEmail,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [_phoneFormatter],
                      decoration: const InputDecoration(
                        labelText: 'Cep Telefonu',
                        hintText: '5XX XXX XX XX',
                        prefixText: '+90 ',
                        prefixIcon: Icon(Icons.phone_iphone_rounded),
                      ),
                      validator: _validatePhone,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        color: color,
        title: formatPrice(draft.subtotal),
        subtitle:
            '${draft.seats.length} yolcu · Koltuk ${draft.seats.join(', ')}',
        buttonLabel: 'Ödemeye Geç',
        onPressed: _continue,
      ),
    );
  }
}
