import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_service_recommender_system/constants/app_constants.dart';
import 'package:mobile_service_recommender_system/models/artisan_model.dart';
import 'package:mobile_service_recommender_system/providers/auth_provider.dart';
import 'package:mobile_service_recommender_system/providers/core_providers.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:mobile_service_recommender_system/widgets/app_button.dart';
import 'package:mobile_service_recommender_system/widgets/app_text_field.dart';
import 'package:mobile_service_recommender_system/widgets/profile_avatar.dart';
import 'package:mobile_service_recommender_system/utils/error_messages.dart';

/// Edits the signed-in account. Everything written here goes to the shared
/// tables, so the change shows in ArtisanHub too.
class ProfileEditScreen extends ConsumerStatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  ConsumerState<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends ConsumerState<ProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  // Artisan-only fields.
  final _businessName = TextEditingController();
  final _description = TextEditingController();
  final _experience = TextEditingController();
  final _basePrice = TextEditingController();

  ArtisanModel? _artisan;
  File? _newPhoto;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _businessName.dispose();
    _description.dispose();
    _experience.dispose();
    _basePrice.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final me = ref.read(authStateProvider).valueOrNull;
    if (me == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }

    _name.text = me.fullName;
    _phone.text = me.phone;
    _address.text = me.address;

    if (me.role == AppConstants.roleArtisan) {
      try {
        final artisan = await ref
            .read(artisanRepositoryProvider)
            .getById(me.uid);
        if (artisan != null) {
          _artisan = artisan;
          _businessName.text = artisan.businessName;
          _description.text = artisan.description;
          _experience.text = '${artisan.yearsOfExperience}';
          _basePrice.text = artisan.basePrice > 0
              ? artisan.basePrice.toStringAsFixed(0)
              : '';
          if (_address.text.isEmpty) _address.text = artisan.address;
        }
      } catch (_) {
        // The form still works with the user row alone.
      }
    }

    if (mounted) setState(() => _loading = false);
  }

  Future<void> _pickPhoto() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked == null || !mounted) return;
    setState(() => _newPhoto = File(picked.path));
  }

  void _snack(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      _snack('Please check the highlighted fields and try again.');
      return;
    }

    final me = ref.read(authStateProvider).valueOrNull;
    if (me == null) return;

    setState(() => _saving = true);
    try {
      var photoUrl = me.photoUrl;
      if (_newPhoto != null) {
        photoUrl = await ref
            .read(storageServiceProvider)
            .uploadProfileImage(userId: me.uid, file: _newPhoto!);
      }

      await ref
          .read(userRepositoryProvider)
          .update(
            me.copyWith(
              fullName: _name.text.trim(),
              phone: _phone.text.trim(),
              address: _address.text.trim(),
              photoUrl: photoUrl,
              updatedAt: DateTime.now(),
            ),
          );

      final artisan = _artisan;
      if (artisan != null) {
        await ref
            .read(artisanRepositoryProvider)
            .update(
              artisan.copyWith(
                businessName: _businessName.text.trim(),
                description: _description.text.trim(),
                yearsOfExperience:
                    int.tryParse(_experience.text.trim()) ??
                    artisan.yearsOfExperience,
                basePrice:
                    double.tryParse(_basePrice.text.trim()) ??
                    artisan.basePrice,
                address: _address.text.trim(),
                logoUrl: photoUrl,
              ),
            );
      }

      if (!mounted) return;
      context.pop();
      _snack('Profile updated');
    } catch (e) {
      if (mounted) {
        _snack(
          'Could not save profile: '
          '${AppError.message(e)}',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(authStateProvider).valueOrNull;
    final isArtisan = me?.role == AppConstants.roleArtisan;

    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Stack(
                        children: [
                          if (_newPhoto != null)
                            CircleAvatar(
                              radius: 44,
                              backgroundImage: FileImage(_newPhoto!),
                            )
                          else
                            ProfileAvatar(
                              name: _name.text.isEmpty
                                  ? (me?.fullName ?? '')
                                  : _name.text,
                              imageUrl: me?.photoUrl,
                              size: 88,
                            ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: IconButton.filled(
                              visualDensity: VisualDensity.compact,
                              onPressed: _pickPhoto,
                              icon: const Icon(Icons.camera_alt, size: 16),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    AppTextField(
                      controller: _name,
                      label: 'Full name',
                      validator: (v) => requiredValidator(v, field: 'Name'),
                      prefixIcon: const Icon(Icons.person_outline),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _phone,
                      label: 'Phone',
                      keyboardType: TextInputType.phone,
                      validator: (v) => requiredValidator(v, field: 'Phone'),
                      prefixIcon: const Icon(Icons.phone_outlined),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _address,
                      label: 'Address',
                      maxLines: 2,
                      prefixIcon: const Icon(Icons.location_on_outlined),
                    ),
                    if (isArtisan) ...[
                      const SizedBox(height: 24),
                      Text('Business', style: AppTextStyles.titleMedium()),
                      const SizedBox(height: 12),
                      AppTextField(
                        controller: _businessName,
                        label: 'Business name',
                        prefixIcon: const Icon(Icons.storefront_outlined),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _description,
                        label: 'About your work',
                        maxLines: 4,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: AppTextField(
                              controller: _experience,
                              label: 'Years of experience',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AppTextField(
                              controller: _basePrice,
                              label: 'Starting price',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 32),
                    AppButton(
                      label: 'Save changes',
                      isLoading: _saving,
                      onPressed: _save,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
