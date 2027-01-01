import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/connectivity/bloc/connectivity_bloc.dart';
import '../../features/connectivity/bloc/connectivity_event.dart';
import '../../features/connectivity/bloc/connectivity_state.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class ConnectivityBanner extends StatelessWidget {
  const ConnectivityBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConnectivityBloc, ConnectivityState>(
      builder: (context, state) {
        final Color color;
        final Color background;
        final IconData icon;
        final String description;

        if (state.isChecking) {
          color = AppColors.info;
          background = AppColors.infoLight;
          icon = Icons.sync_rounded;
          description = 'Checking available network connections.';
        } else if (state.isOnline) {
          color = AppColors.success;
          background = AppColors.successLight;

          icon = state.isWifi
              ? Icons.wifi_rounded
              : state.isMobile
              ? Icons.signal_cellular_alt_rounded
              : Icons.language_rounded;

          description = 'Network available for synchronization.';
        } else if (state.isOffline) {
          color = AppColors.error;
          background = AppColors.errorLight;
          icon = Icons.wifi_off_rounded;

          description =
              'Grievances remain saved on your device. '
              'Connect to a network to synchronize.';
        } else {
          color = AppColors.warning;
          background = AppColors.warningLight;
          icon = Icons.warning_amber_rounded;

          description = state.errorMessage.isNotEmpty
              ? state.errorMessage
              : 'Unable to determine network status.';
        }

        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withAlpha(50)),
          ),
          child: Row(
            children: [
              if (state.isChecking)
                SizedBox(
                  height: 28,
                  width: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: color,
                  ),
                )
              else
                Icon(icon, color: color, size: 30),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.connectionName,
                      style: AppTextStyles.title.copyWith(color: color),
                    ),
                    const SizedBox(height: 5),
                    Text(description, style: AppTextStyles.bodySmall),
                  ],
                ),
              ),

              IconButton(
                tooltip: 'Check network',
                onPressed: state.isChecking
                    ? null
                    : () {
                        final bloc = context.read<ConnectivityBloc>();

                        if (state.status == NetworkStatus.failure) {
                          bloc.add(const ConnectivityStarted());
                        } else {
                          bloc.add(const ConnectivityCheckRequested());
                        }
                      },
                icon: Icon(Icons.refresh_rounded, color: color),
              ),
            ],
          ),
        );
      },
    );
  }
}
