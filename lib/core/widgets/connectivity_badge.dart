import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/connectivity/bloc/connectivity_bloc.dart';
import '../../features/connectivity/bloc/connectivity_state.dart';

import '../theme/app_colors.dart';

class ConnectivityBadge extends StatelessWidget {
  const ConnectivityBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConnectivityBloc, ConnectivityState>(
      builder: (context, state) {
        final Color color;
        final Color background;
        final IconData icon;
        final String title;

        if (state.isChecking) {
          color = AppColors.textSecondary;
          background = AppColors.background;
          icon = Icons.sync_rounded;
          title = 'Checking';
        } else if (state.isOnline) {
          color = AppColors.success;
          background = AppColors.successLight;

          icon = state.isWifi
              ? Icons.wifi_rounded
              : state.isMobile
              ? Icons.signal_cellular_alt_rounded
              : Icons.language_rounded;

          title = 'Online';
        } else if (state.isOffline) {
          color = AppColors.error;
          background = AppColors.errorLight;
          icon = Icons.wifi_off_rounded;
          title = 'Offline';
        } else {
          color = AppColors.warning;
          background = AppColors.warningLight;
          icon = Icons.warning_amber_rounded;
          title = 'Unknown';
        }

        return Tooltip(
          message: state.connectionName,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 15, color: color),
                const SizedBox(width: 5),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
