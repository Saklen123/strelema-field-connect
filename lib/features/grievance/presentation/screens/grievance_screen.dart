import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../../core/widgets/app_error_state.dart';
import '../../../../core/widgets/section_header.dart';

import '../bloc/grievance_bloc.dart';
import '../bloc/grievance_event.dart';
import '../bloc/grievance_state.dart';

import '../widgets/sentiment_selector.dart';
import '../widgets/photo_attachment.dart';

class GrievanceScreen extends StatefulWidget {
  const GrievanceScreen({super.key});

  @override
  State<GrievanceScreen> createState() => _GrievanceScreenState();
}

class _GrievanceScreenState extends State<GrievanceScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _notesController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();

  bool _isPickingImage = false;
  bool _submissionLocked = false;

  @override
  void initState() {
    super.initState();
    _recoverLostImage();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _notesController.dispose();

    super.dispose();
  }

  Future<void> _recoverLostImage() async {
    try {
      final response = await _imagePicker.retrieveLostData();

      if (!mounted || response.isEmpty) return;

      final files = response.files;

      if (files != null && files.isNotEmpty) {
        final bloc = context.read<GrievanceBloc>();

        if (bloc.state.status == GrievanceStatus.loading) {
          await bloc.stream.firstWhere(
            (state) => state.status != GrievanceStatus.loading,
          );
        }

        if (!mounted) return;

        bloc.add(GrievancePhotoSelected(files.first.path));
      }
    } catch (_) {
      // Image recovery is optional.
    }
  }

  Future<void> _showPhotoOptions() async {
    if (_isPickingImage || _submissionLocked) return;

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Add Photo', style: AppTextStyles.heading2),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(
                    Icons.camera_alt_outlined,
                    color: AppColors.primary,
                  ),
                  title: const Text('Take Photo'),
                  subtitle: const Text('Capture using camera'),
                  onTap: () {
                    Navigator.pop(sheetContext, ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.photo_library_outlined,
                    color: AppColors.primary,
                  ),
                  title: const Text('Choose from Gallery'),
                  subtitle: const Text('Select an existing image'),
                  onTap: () {
                    Navigator.pop(sheetContext, ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );

    if (source == null || !mounted) return;

    setState(() {
      _isPickingImage = true;
    });

    try {
      final image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 75,
        maxWidth: 1600,
        maxHeight: 1600,
      );

      if (!mounted || image == null) return;

      context.read<GrievanceBloc>().add(GrievancePhotoSelected(image.path));
    } on PlatformException {
      if (!mounted) return;

      _showMessage(
        'Unable to access the camera or gallery. '
        'Please check your permissions.',
      );
    } catch (_) {
      if (!mounted) return;

      _showMessage('Unable to select photo.');
    } finally {
      if (mounted) {
        setState(() {
          _isPickingImage = false;
        });
      }
    }
  }

  void _submitGrievance() {
    if (_submissionLocked || _isPickingImage) return;

    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final bloc = context.read<GrievanceBloc>();

    if (!bloc.state.canSubmit) {
      _showMessage('Please select a client, ward and issue category.');

      return;
    }

    setState(() {
      _submissionLocked = true;
    });

    bloc.add(
      GrievanceSubmitted(
        citizenName: _nameController.text,
        mobileNumber: _mobileController.text,
        notes: _notesController.text,
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showSuccessDialog(String grievanceId) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 80,
                width: 80,
                decoration: const BoxDecoration(
                  color: AppColors.successLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_outline_rounded,
                  color: AppColors.success,
                  size: 48,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Grievance Saved!',
                textAlign: TextAlign.center,
                style: AppTextStyles.heading2,
              ),
              const SizedBox(height: 12),
              const Text(
                'The grievance has been saved securely '
                'in local app storage.',
                textAlign: TextAlign.center,
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.warningLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Pending Synchronization',
                  style: TextStyle(
                    color: AppColors.warning,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Reference: ${grievanceId.substring(0, 8).toUpperCase()}',
                style: AppTextStyles.bodySmall,
              ),
              const SizedBox(height: 24),
              AppButton(
                title: 'Done',
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
              ),
            ],
          ),
        );
      },
    );

    if (!mounted) return;

    _nameController.clear();
    _mobileController.clear();
    _notesController.clear();

    _formKey.currentState?.reset();

    context.read<GrievanceBloc>().add(const GrievanceReset());

    setState(() {
      _submissionLocked = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GrievanceBloc, GrievanceState>(
      listenWhen: (previous, current) =>
          previous.status != current.status ||
          previous.errorMessage != current.errorMessage,
      listener: (context, state) {
        if (state.status == GrievanceStatus.success) {
          _showSuccessDialog(state.submittedId!);
        } else if (state.status == GrievanceStatus.ready &&
            state.errorMessage.isNotEmpty) {
          if (_submissionLocked) {
            setState(() {
              _submissionLocked = false;
            });
          }

          _showMessage(state.errorMessage);
        }
      },
      builder: (context, state) {
        if (state.status == GrievanceStatus.initial ||
            state.status == GrievanceStatus.loading) {
          return const AppLoading(message: 'Loading grievance form...');
        }

        if (state.status == GrievanceStatus.failure) {
          return AppErrorState(
            title: 'Unable to load grievance form',
            message: state.errorMessage,
            onRetry: () {
              context.read<GrievanceBloc>().add(const GrievanceStarted());
            },
          );
        }

        return _buildForm(context, state);
      },
    );
  }

  Widget _buildForm(BuildContext context, GrievanceState state) {
    final bloc = context.read<GrievanceBloc>();

    final isBusy =
        state.isSubmitting ||
        state.status == GrievanceStatus.success ||
        _submissionLocked ||
        _isPickingImage;

    final loadingWards = state.status == GrievanceStatus.loadingWards;

    return Stack(
      children: [
        AbsorbPointer(
          absorbing: isBusy,
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                const Text('Register Grievance', style: AppTextStyles.heading2),
                const SizedBox(height: 6),
                const Text(
                  'Capture citizen concerns and field feedback.',
                  style: AppTextStyles.bodySmall,
                ),
                const SizedBox(height: 20),

                _buildOfflineBanner(),

                const SizedBox(height: 24),

                // CITIZEN INFORMATION
                const SectionHeader(
                  title: 'Citizen Information',
                  subtitle: 'Enter citizen contact details',
                ),

                const SizedBox(height: 12),

                AppCard(
                  child: Column(
                    children: [
                      AppTextField(
                        label: 'Citizen Name',
                        hint: 'Enter full name',
                        controller: _nameController,
                        prefixIcon: Icons.person_outline_rounded,
                        requiredField: true,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Citizen name is required';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 18),
                      AppTextField(
                        label: 'Mobile Number',
                        hint: 'Enter 10-digit mobile number',
                        controller: _mobileController,
                        prefixIcon: Icons.phone_android_outlined,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        requiredField: true,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        validator: (value) {
                          if (value == null ||
                              !RegExp(r'^[0-9]{10}$').hasMatch(value.trim())) {
                            return 'Enter a valid mobile number';
                          }

                          return null;
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // CONSTITUENCY INFORMATION
                const SectionHeader(
                  title: 'Constituency Information',
                  subtitle: 'Select the client and issue details',
                ),

                const SizedBox(height: 12),

                AppCard(
                  child: Column(
                    children: [
                      _buildDropdown(
                        key: ValueKey('client-${state.selectedClient?.id}'),
                        label: 'Select Client',
                        hint: 'Choose client',
                        icon: Icons.groups_outlined,
                        value: state.selectedClient?.id,
                        items: state.clients.map((client) {
                          return DropdownMenuItem<int>(
                            value: client.id,
                            child: Text(
                              client.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: loadingWards
                            ? null
                            : (value) {
                                if (value != null) {
                                  bloc.add(GrievanceClientChanged(value));
                                }
                              },
                      ),

                      const SizedBox(height: 18),

                      if (state.selectedClient != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                color: AppColors.primary,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${state.selectedClient!.constituency}, '
                                  '${state.selectedClient!.district}',
                                  style: AppTextStyles.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ),

                      _buildDropdown(
                        key: ValueKey(
                          'ward-${state.selectedClient?.id}-'
                          '${state.selectedWard?.id}',
                        ),
                        label: 'Select Ward',
                        hint: loadingWards
                            ? 'Loading wards...'
                            : state.selectedClient == null
                            ? 'Select client first'
                            : 'Choose ward',
                        icon: Icons.location_city_outlined,
                        value: state.selectedWard?.id,
                        items: state.wards.map((ward) {
                          return DropdownMenuItem<int>(
                            value: ward.id,
                            child: Text(
                              ward.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: loadingWards || state.wards.isEmpty
                            ? null
                            : (value) {
                                if (value != null) {
                                  bloc.add(GrievanceWardChanged(value));
                                }
                              },
                      ),

                      if (loadingWards)
                        const Padding(
                          padding: EdgeInsets.only(top: 10),
                          child: LinearProgressIndicator(),
                        ),

                      if (!loadingWards &&
                          state.selectedClient != null &&
                          state.wards.isEmpty)
                        TextButton(
                          onPressed: () {
                            bloc.add(
                              GrievanceClientChanged(state.selectedClient!.id),
                            );
                          },
                          child: const Text('Retry loading wards'),
                        ),

                      const SizedBox(height: 18),

                      _buildDropdown(
                        key: ValueKey('category-${state.selectedCategory?.id}'),
                        label: 'Issue Category',
                        hint: 'Choose issue category',
                        icon: Icons.category_outlined,
                        value: state.selectedCategory?.id,
                        items: state.categories.map((category) {
                          return DropdownMenuItem<int>(
                            value: category.id,
                            child: Text(
                              category.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: loadingWards
                            ? null
                            : (value) {
                                if (value != null) {
                                  bloc.add(GrievanceCategoryChanged(value));
                                }
                              },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // SENTIMENT
                const SectionHeader(
                  title: 'Citizen Sentiment',
                  subtitle: 'Select the citizen feedback sentiment',
                ),

                const SizedBox(height: 12),

                SentimentSelector(
                  selected: state.sentiment,
                  onChanged: loadingWards
                      ? null
                      : (sentiment) {
                          bloc.add(GrievanceSentimentChanged(sentiment));
                        },
                ),

                const SizedBox(height: 24),

                // PHOTO
                const SectionHeader(
                  title: 'Photo Attachment',
                  subtitle: 'Add supporting evidence (optional)',
                ),

                const SizedBox(height: 12),

                PhotoAttachment(
                  photoPath: state.photoPath,
                  onPickPhoto: loadingWards ? null : _showPhotoOptions,
                  onRemovePhoto: loadingWards
                      ? null
                      : () {
                          bloc.add(const GrievancePhotoRemoved());
                        },
                ),

                const SizedBox(height: 24),

                // NOTES
                const SectionHeader(
                  title: 'Additional Notes',
                  subtitle: 'Describe the issue in more detail',
                ),

                const SizedBox(height: 12),

                AppTextField(
                  label: 'Notes',
                  hint: 'Enter grievance description...',
                  controller: _notesController,
                  maxLines: 5,
                  maxLength: 1000,
                ),

                const SizedBox(height: 24),

                // SUBMIT BUTTON
                AppButton(
                  title: 'Save Grievance',
                  icon: Icons.save_outlined,
                  isLoading: state.isSubmitting,
                  onPressed: isBusy || loadingWards ? null : _submitGrievance,
                ),

                const SizedBox(height: 12),

                const Text(
                  'Your grievance will be stored locally '
                  'and can be synchronized later.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySmall,
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),

        if (state.isSubmitting)
          Positioned.fill(
            child: ColoredBox(
              color: Colors.black26,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 18),
                      Text('Saving grievance...', style: AppTextStyles.title),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildOfflineBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.infoLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        children: [
          Icon(Icons.storage_rounded, color: AppColors.primary, size: 30),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Offline Storage Enabled', style: AppTextStyles.title),
                SizedBox(height: 4),
                Text(
                  'Save grievances even without internet.',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required Key key,
    required String label,
    required String hint,
    required IconData icon,
    required int? value,
    required List<DropdownMenuItem<int>> items,
    required ValueChanged<int?>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: label,
            style: AppTextStyles.label,
            children: const [
              TextSpan(
                text: ' *',
                style: TextStyle(color: AppColors.error),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<int>(
          key: key,
          initialValue: value,
          isExpanded: true,
          items: items,
          onChanged: onChanged,
          decoration: InputDecoration(hintText: hint, prefixIcon: Icon(icon)),
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          validator: (value) {
            if (value == null) {
              return '$label is required';
            }

            return null;
          },
        ),
      ],
    );
  }
}
