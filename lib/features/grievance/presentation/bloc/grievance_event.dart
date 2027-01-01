import 'package:equatable/equatable.dart';

import '../../domain/entities/grievance_entity.dart';

abstract class GrievanceEvent extends Equatable {
  const GrievanceEvent();

  @override
  List<Object?> get props => [];
}

class GrievanceStarted extends GrievanceEvent {
  const GrievanceStarted();
}

class GrievanceClientChanged extends GrievanceEvent {
  final int clientId;

  const GrievanceClientChanged(this.clientId);

  @override
  List<Object?> get props => [clientId];
}

class GrievanceWardChanged extends GrievanceEvent {
  final int wardId;

  const GrievanceWardChanged(this.wardId);

  @override
  List<Object?> get props => [wardId];
}

class GrievanceCategoryChanged extends GrievanceEvent {
  final int categoryId;

  const GrievanceCategoryChanged(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

class GrievanceSentimentChanged extends GrievanceEvent {
  final CitizenSentiment sentiment;

  const GrievanceSentimentChanged(this.sentiment);

  @override
  List<Object?> get props => [sentiment];
}

class GrievancePhotoSelected extends GrievanceEvent {
  final String path;

  const GrievancePhotoSelected(this.path);

  @override
  List<Object?> get props => [path];
}

class GrievancePhotoRemoved extends GrievanceEvent {
  const GrievancePhotoRemoved();
}

class GrievanceSubmitted extends GrievanceEvent {
  final String citizenName;
  final String mobileNumber;
  final String notes;

  const GrievanceSubmitted({
    required this.citizenName,
    required this.mobileNumber,
    required this.notes,
  });

  @override
  List<Object?> get props => [citizenName, mobileNumber, notes];
}

class GrievanceReset extends GrievanceEvent {
  const GrievanceReset();
}
