import '../../domain/entities/dashboard_entity.dart';

class DashboardModel extends DashboardEntity {
  const DashboardModel({
    required super.clientId,
    required super.totalVoters,
    required super.totalBooths,
    required super.voterOutreach,
    required super.resolvedGrievances,
    required super.pendingGrievances,
    required super.positiveSentiment,
    required super.neutralSentiment,
    required super.negativeSentiment,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    final sentiment = json['sentiment'] as Map<String, dynamic>;

    return DashboardModel(
      clientId: json['client_id'] as int,
      totalVoters: json['total_voters'] as int,
      totalBooths: json['total_booths'] as int,
      voterOutreach: (json['voter_outreach'] as num).toDouble(),
      resolvedGrievances: json['resolved_grievances'] as int,
      pendingGrievances: json['pending_grievances'] as int,
      positiveSentiment: (sentiment['positive'] as num).toDouble(),
      neutralSentiment: (sentiment['neutral'] as num).toDouble(),
      negativeSentiment: (sentiment['negative'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'client_id': clientId,
      'total_voters': totalVoters,
      'total_booths': totalBooths,
      'voter_outreach': voterOutreach,
      'resolved_grievances': resolvedGrievances,
      'pending_grievances': pendingGrievances,
      'sentiment': {
        'positive': positiveSentiment,
        'neutral': neutralSentiment,
        'negative': negativeSentiment,
      },
    };
  }
}
