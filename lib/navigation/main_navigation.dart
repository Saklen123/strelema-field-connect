import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/di/injection_container.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/connectivity_badge.dart';

// DASHBOARD
import '../features/dashboard/presentation/bloc/dashboard_bloc.dart';
import '../features/dashboard/presentation/bloc/dashboard_event.dart';
import '../features/dashboard/presentation/screens/dashboard_screen.dart';

// GRIEVANCE
import '../features/grievance/presentation/bloc/grievance_bloc.dart';
import '../features/grievance/presentation/bloc/grievance_event.dart';
import '../features/grievance/presentation/bloc/grievance_state.dart';
import '../features/grievance/presentation/screens/grievance_screen.dart';

// CONNECTIVITY
import '../features/connectivity/bloc/connectivity_bloc.dart';
import '../features/connectivity/bloc/connectivity_event.dart';

// SYNC
import '../features/sync/presentation/bloc/sync_bloc.dart';
import '../features/sync/presentation/bloc/sync_event.dart';
import '../features/sync/presentation/screens/sync_screen.dart';

class MainNavigation extends StatelessWidget {
  const MainNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<DashboardBloc>(
          create: (_) => sl<DashboardBloc>()..add(const DashboardStarted()),
        ),

        BlocProvider<GrievanceBloc>(
          create: (_) => sl<GrievanceBloc>()..add(const GrievanceStarted()),
        ),

        BlocProvider<ConnectivityBloc>(
          lazy: false,
          create: (_) =>
              sl<ConnectivityBloc>()..add(const ConnectivityStarted()),
        ),

        BlocProvider<SyncBloc>(
          lazy: false,
          create: (_) => sl<SyncBloc>()..add(const SyncQueueRequested()),
        ),
      ],

      child: BlocListener<GrievanceBloc, GrievanceState>(
        listenWhen: (previous, current) =>
            previous.status != current.status &&
            current.status == GrievanceStatus.success,

        listener: (context, state) {
          // Automatically update sync queue after saving.
          context.read<SyncBloc>().add(const SyncQueueRequested());
        },

        child: const _MainNavigationView(),
      ),
    );
  }
}

class _MainNavigationView extends StatefulWidget {
  const _MainNavigationView();

  @override
  State<_MainNavigationView> createState() => _MainNavigationViewState();
}

class _MainNavigationViewState extends State<_MainNavigationView>
    with WidgetsBindingObserver {
  int _currentIndex = 0;

  static const List<Widget> _screens = [
    DashboardScreen(),
    GrievanceScreen(),
    SyncScreen(),
  ];

  static const List<String> _titles = ['Dashboard', 'Grievance', 'Sync Queue'];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<ConnectivityBloc>().add(const ConnectivityCheckRequested());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    super.dispose();
  }

  void _onTabChanged(int index) {
    if (_currentIndex == index) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _currentIndex = index;
    });

    // Reload stored records when opening Sync Queue.
    if (index == 2) {
      final bloc = context.read<SyncBloc>();

      if (!bloc.state.isSyncing) {
        bloc.add(const SyncQueueRequested());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: Row(
          children: [
            Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: Colors.white12,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.analytics_outlined,
                color: AppColors.secondary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Strelema Field Connect',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _titles[_currentIndex],
                    style: const TextStyle(fontSize: 11, color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),

        actions: const [
          Center(child: ConnectivityBadge()),
          SizedBox(width: 12),
        ],
      ),

      body: SafeArea(
        top: false,
        bottom: false,
        child: IndexedStack(index: _currentIndex, children: _screens),
      ),

      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _onTabChanged,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(Icons.assignment_rounded),
              label: 'Grievance',
            ),
            NavigationDestination(
              icon: Icon(Icons.sync_outlined),
              selectedIcon: Icon(Icons.sync_rounded),
              label: 'Sync Queue',
            ),
          ],
        ),
      ),
    );
  }
}
