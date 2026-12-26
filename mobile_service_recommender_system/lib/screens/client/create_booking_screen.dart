import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:mobile_service_recommender_system/constants/app_constants.dart';
import 'package:mobile_service_recommender_system/models/booking_model.dart';
import 'package:mobile_service_recommender_system/providers/auth_provider.dart';
import 'package:mobile_service_recommender_system/providers/core_providers.dart';
import 'package:mobile_service_recommender_system/providers/ui_providers.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:mobile_service_recommender_system/widgets/app_button.dart';
import 'package:mobile_service_recommender_system/widgets/app_text_field.dart';
import 'package:mobile_service_recommender_system/utils/error_messages.dart';

class CreateBookingScreen extends ConsumerStatefulWidget {
  const CreateBookingScreen({super.key, this.artisanId});

  final String? artisanId;

  @override
  ConsumerState<CreateBookingScreen> createState() =>
      _CreateBookingScreenState();
}

class _CreateBookingScreenState extends ConsumerState<CreateBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _address = TextEditingController();
  final _notes = TextEditingController();
  DateTime? _scheduled;
  bool _loading = false;
  final _picker = ImagePicker();
  // Photos of the job. A client can attach as many as they like.
  final List<File> _images = [];

  @override
  void dispose() {
    _address.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      initialDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
    );
    if (time == null) return;
    setState(() {
      _scheduled = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _pickImages() async {
    final picked = await _picker.pickMultiImage(imageQuality: 80);
    if (picked.isEmpty || !mounted) return;
    setState(() => _images.addAll(picked.map((x) => File(x.path))));
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      _showMessage('Please check the highlighted fields and try again.');
      return;
    }
    if (_scheduled == null) {
      _showMessage('Please select date and time');
      return;
    }

    final me = ref.read(authStateProvider).valueOrNull;
    if (me == null) {
      _showMessage('Please sign in to book.');
      return;
    }

    final artisan = widget.artisanId != null
        ? ref.read(artisanByIdProvider(widget.artisanId!))
        : null;
    if (artisan == null) {
      _showMessage('Could not find that artisan — please try again.');
      return;
    }

    setState(() => _loading = true);
    try {
      // Persist to the shared `bookings` table, so the request shows up for
      // the artisan in both apps.
      final now = DateTime.now();
      final created = await ref
          .read(bookingRepositoryProvider)
          .create(
            BookingModel(
              id: '',
              clientId: me.uid,
              artisanId: artisan.userId,
              clientName: me.fullName,
              artisanName: artisan.name,
              serviceName: artisan.categoryName,
              categoryId: artisan.categoryId,
              description: _notes.text.trim(),
              scheduledDate: _scheduled!,
              scheduledTime: DateFormat.jm().format(_scheduled!),
              address: _address.text.trim(),
              latitude: artisan.latitude,
              longitude: artisan.longitude,
              status: AppConstants.bookingStatusPending,
              createdAt: now,
              updatedAt: now,
            ),
          );

      // Upload the photos once the row exists, then attach the urls.
      if (_images.isNotEmpty) {
        final storage = ref.read(storageServiceProvider);
        final urls = <String>[];
        for (final file in _images) {
          try {
            urls.add(
              await storage.uploadBookingImage(
                bookingId: created.id,
                file: file,
              ),
            );
          } catch (_) {
            // One bad photo should not lose the booking.
          }
        }
        if (urls.isNotEmpty) {
          await ref
              .read(bookingRepositoryProvider)
              .attachImages(created.id, urls);
        }
      }

      if (!mounted) return;
      context.pop();
      _showMessage('Booking request sent');
    } catch (e) {
      if (mounted) {
        _showMessage(
          'Could not send booking: '
          '${AppError.message(e)}',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final artisan = widget.artisanId != null
        ? ref.watch(artisanByIdProvider(widget.artisanId!))
        : null;

    return Scaffold(
      appBar: AppBar(title: const Text('New booking')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (artisan != null)
                Text(
                  'Booking with ${artisan.name}',
                  style: AppTextStyles.titleLarge(),
                ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today),
                label: Text(
                  _scheduled == null
                      ? 'Select date & time'
                      : DateFormat.yMMMd().add_jm().format(_scheduled!),
                ),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _address,
                label: 'Service address',
                maxLines: 2,
                validator: (v) => requiredValidator(v, field: 'Address'),
                prefixIcon: const Icon(Icons.location_on_outlined),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _notes,
                label: 'Notes (optional)',
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Photos (optional)',
                  style: AppTextStyles.titleSmall(),
                ),
              ),
              const SizedBox(height: 8),
              if (_images.isNotEmpty) ...[
                SizedBox(
                  height: 100,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _images.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) => Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(
                            _images[i],
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 2,
                          right: 2,
                          child: IconButton.filledTonal(
                            visualDensity: VisualDensity.compact,
                            onPressed: () =>
                                setState(() => _images.removeAt(i)),
                            icon: const Icon(Icons.close, size: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              OutlinedButton.icon(
                onPressed: _pickImages,
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: Text(
                  _images.isEmpty
                      ? 'Add photos of the job'
                      : 'Add more photos (${_images.length})',
                ),
              ),
              const SizedBox(height: 24),
              AppButton(
                label: 'Confirm booking',
                isLoading: _loading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
