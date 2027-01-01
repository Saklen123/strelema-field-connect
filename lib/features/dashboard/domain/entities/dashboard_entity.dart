import 'package:equatable/equatable.dart';

class DashboardEntity extends Equatable {
  final int clientId;
  final int totalVoters;
  final int totalBooths;
  final double voterOutreach;
  final int resolvedGrievances;
  final int pendingGrievances;
  final double positiveSentiment;
  final double neutralSentiment;
  final double negativeSentiment;

  const DashboardEntity({
    required this.clientId,
    required this.totalVoters,
    required this.totalBooths,
    required this.voterOutreach,
    required this.resolvedGrievances,
    required this.pendingGrievances,
    required this.positiveSentiment,
    required this.neutralSentiment,
    required this.negativeSentiment,
  });

  int get totalGrievances => resolvedGrievances + pendingGrievances;

  double get resolutionRate {
    if (totalGrievances == 0) return 0;

    return resolvedGrievances / totalGrievances * 100;
  }

  @override
  List<Object?> get props => [
    clientId,
    totalVoters,
    totalBooths,
    voterOutreach,
    resolvedGrievances,
    pendingGrievances,
    positiveSentiment,
    neutralSentiment,
    negativeSentiment,
  ];
}
