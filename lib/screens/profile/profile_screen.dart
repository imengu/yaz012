import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/mock_data.dart';
import '../../state/app_state.dart';
import '../../utils/formatters.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = context.watch<AppState>();
    final initials = MockData.userName.split(' ').map((p) => p[0]).join();
    final activeCount = state.tickets.where((t) => !t.isCancelled).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: theme.colorScheme.primary,
                    child: Text(
                      initials,
                      style: TextStyle(
                        color: theme.colorScheme.onPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          MockData.userName,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          MockData.userEmail,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Gezgin Üye',
                            style: TextStyle(
                              color: Colors.amber.shade900,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _StatCard(
                icon: Icons.confirmation_number_rounded,
                label: 'Bilet',
                value: '$activeCount',
              ),
              const SizedBox(width: 12),
              _StatCard(
                icon: Icons.upcoming_rounded,
                label: 'Yaklaşan',
                value: '${state.upcomingTickets.length}',
              ),
              const SizedBox(width: 12),
              _StatCard(
                icon: Icons.account_balance_wallet_rounded,
                label: 'Harcama',
                value: formatPrice(state.totalSpent),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _SectionLabel('Ayarlar'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Karanlık mod'),
                  value: state.themeMode == ThemeMode.dark,
                  onChanged: state.setDarkMode,
                ),
                const Divider(height: 1, indent: 56),
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_outlined),
                  title: const Text('Sefer bildirimleri'),
                  subtitle: const Text('Kalkıştan 2 saat önce hatırlat'),
                  value: state.notifications,
                  onChanged: state.setNotifications,
                ),
                const Divider(height: 1, indent: 56),
                const ListTile(
                  leading: Icon(Icons.language_rounded),
                  title: Text('Dil'),
                  trailing: Text('Türkçe'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SectionLabel('Destek'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.help_outline_rounded),
                  title: const Text('Sıkça Sorulan Sorular'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showFaq(context),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: const Text('Uygulama Hakkında'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => showAboutDialog(
                    context: context,
                    applicationName: 'Seyyah',
                    applicationVersion: '1.0.0',
                    applicationIcon: Icon(
                      Icons.travel_explore_rounded,
                      size: 40,
                      color: theme.colorScheme.primary,
                    ),
                    children: const [
                      Text(
                        'YAZ012 Mobil Programlama dersi için geliştirilmiş otobüs, uçak, '
                        'tren ve feribot bileti satın alma uygulaması.\n\n'
                        'Tüm seferler, firmalar, fiyatlar ve ödemeler örnek (mock) veridir.',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showFaq(BuildContext context) {
    const faqs = [
      (
        'Biletimi nasıl iptal ederim?',
        'Biletlerim > bilete dokun > "Bileti İptal Et". Kalkışa kadar %10 kesintiyle iade yapılır.',
      ),
      (
        'Otobüste neden cinsiyet soruluyor?',
        'Yan yana koltuklarda farklı cinsiyetten, birbirini tanımayan yolcuların oturmaması için.',
      ),
      (
        'İndirim kodlarını nerede kullanırım?',
        'Ödeme adımındaki "İndirim kodu" alanında. Kodları ana sayfadaki kampanyalardan kopyalayabilirsin.',
      ),
    ];
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
          children: [
            for (final (q, a) in faqs)
              ExpansionTile(
                title: Text(
                  q,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                children: [Text(a)],
              ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: theme.colorScheme.primary),
              const SizedBox(height: 10),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
