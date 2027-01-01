import 'package:equatable/equatable.dart';

import '../../../dashboard/domain/entities/client_entity.dart';
import '../../../dashboard/domain/entities/ward_entity.dart';

import '../../domain/entities/category_entity.dart';
import '../../domain/entities/grievance_entity.dart';

enum GrievanceStatus {
  initial,
  loading,
  ready,
  loadingWards,
  submitting,
  success,
  failure,
}

class GrievanceState extends Equatable {
  final GrievanceStatus status;

  final List<ClientEntity> clients;
  final List<WardEntity> wards;
  final List<CategoryEntity> categories;

  final ClientEntity? selectedClient;
  final WardEntity? selectedWard;
  final CategoryEntity? selectedCategory;

  final CitizenSentiment sentiment;

  final String? photoPath;
  final String? submittedId;
  final String errorMessage;

  const GrievanceState({
    this.status = GrievanceStatus.initial,
    this.clients = const [],
    this.wards = const [],
    this.categories = const [],
    this.selectedClient,
    this.selectedWard,
    this.selectedCategory,
    this.sentiment = CitizenSentiment.neutral,
    this.photoPath,
    this.submittedId,
    this.errorMessage = '',
  });

  bool get isSubmitting => status == GrievanceStatus.submitting;

  bool get canSubmit =>
      status == GrievanceStatus.ready &&
      selectedClient != null &&
      selectedWard != null &&
      selectedCategory != null;

  GrievanceState copyWith({
    GrievanceStatus? status,
    List<ClientEntity>? clients,
    List<WardEntity>? wards,
    List<CategoryEntity>? categories,
    ClientEntity? selectedClient,
    WardEntity? selectedWard,
    CategoryEntity? selectedCategory,
    CitizenSentiment? sentiment,
    String? photoPath,
    String? submittedId,
    String? errorMessage,
    bool clearClient = false,
    bool clearWard = false,
    bool clearCategory = false,
    bool clearPhoto = false,
    bool clearSubmittedId = false,
  }) {
    return GrievanceState(
      status: status ?? this.status,
      clients: clients ?? this.clients,
      wards: wards ?? this.wards,
      categories: categories ?? this.categories,
      selectedClient: clearClient
          ? null
          : selectedClient ?? this.selectedClient,
      selectedWard: clearWard ? null : selectedWard ?? this.selectedWard,
      selectedCategory: clearCategory
          ? null
          : selectedCategory ?? this.selectedCategory,
      sentiment: sentiment ?? this.sentiment,
      photoPath: clearPhoto ? null : photoPath ?? this.photoPath,
      submittedId: clearSubmittedId ? null : submittedId ?? this.submittedId,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    clients,
    wards,
    categories,
    selectedClient,
    selectedWard,
    selectedCategory,
    sentiment,
    photoPath,
    submittedId,
    errorMessage,
  ];
}
