import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import 'profile/profile_screen.dart';
import 'search/search_screen.dart';
import 'tickets/my_tickets_screen.dart';

/// Alt menülü ana iskelet: Ara, Biletlerim, Profil.
class ShellScreen extends StatelessWidget {
  const ShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final upcoming = state.upcomingTickets.length;

    return Scaffold(
      body: IndexedStack(
        index: state.tabIndex,
        children: const [SearchScreen(), MyTicketsScreen(), ProfileScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: state.tabIndex,
        onDestinationSelected: state.setTab,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.search_rounded),
            label: 'Ara',
          ),
          NavigationDestination(
            icon: Badge.count(
              count: upcoming,
              isLabelVisible: upcoming > 0,
              child: const Icon(Icons.confirmation_number_outlined),
            ),
            selectedIcon: Badge.count(
              count: upcoming,
              isLabelVisible: upcoming > 0,
              child: const Icon(Icons.confirmation_number_rounded),
            ),
            label: 'Biletlerim',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
