import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/design_tokens.dart';
import '../../core/services/larva_report_service.dart';
import '../../models/larva_report.dart';
import '../widgets/shared_button_styles.dart';

class LarvaReportScreen extends StatefulWidget {
  const LarvaReportScreen({super.key});

  @override
  State<LarvaReportScreen> createState() => _LarvaReportScreenState();
}

class _LarvaReportScreenState extends State<LarvaReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final LarvaReportService _reportService = LarvaReportService();
  final ImagePicker _imagePicker = ImagePicker();

  // Form controllers
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _larvaCountController = TextEditingController();

  // Form data
  String _selectedDistrict = 'Dhaka';
  String _selectedDivision = 'Dhaka';
  String _selectedWaterSource = 'Container';
  String _selectedWaterCondition = 'Clear';
  String _selectedUrgency = 'medium';
  List<File> _selectedImages = [];
  Position? _currentPosition;

  // UI state
  bool _isLoading = false;
  bool _isSubmitting = false;

  final List<String> _waterSources = [
    'Container',
    'Tire',
    'Drainage',
    'Pond',
    'Puddle',
    'Flower pot',
    'Other'
  ];

  final List<String> _waterConditions = [
    'Clear',
    'Stagnant',
    'With debris',
    'Dirty',
    'With organic matter'
  ];

  final List<String> _urgencyLevels = [
    'low',
    'medium',
    'high',
    'critical'
  ];

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _addressController.dispose();
    _descriptionController.dispose();
    _larvaCountController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _currentPosition = position;
      });
    } catch (e) {
      // Handle location error
    }
  }

  Future<void> _takePhoto() async {
    try {
      final XFile? photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );
      
      if (photo != null) {
        setState(() {
          _selectedImages.add(File(photo.path));
        });
      }
    } catch (e) {
      _showErrorSnackBar('Failed to take photo: $e');
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final XFile? photo = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      
      if (photo != null) {
        setState(() {
          _selectedImages.add(File(photo.path));
        });
      }
    } catch (e) {
      _showErrorSnackBar('Failed to pick image: $e');
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  Future<void> _submitReport() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedImages.isEmpty) {
      _showErrorSnackBar('Please take at least one photo');
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final report = await _reportService.submitLarvaReport(
        district: _selectedDistrict,
        division: _selectedDivision,
        address: _addressController.text,
        latitude: _currentPosition?.latitude ?? 23.7465,
        longitude: _currentPosition?.longitude ?? 90.3840,
        waterSource: _selectedWaterSource,
        waterCondition: _selectedWaterCondition,
        larvaCount: int.parse(_larvaCountController.text),
        urgencyLevel: _selectedUrgency,
        description: _descriptionController.text,
        imageFiles: _selectedImages,
      );

      if (mounted) {
        _showSuccessDialog(report);
      }
    } catch (e) {
      _showErrorSnackBar('Failed to submit report: $e');
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  void _showSuccessDialog(LarvaReport report) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Report Submitted Successfully!',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Report ID: ${report.id}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Status: ${report.statusDisplayName}',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your report has been submitted to the health authorities. You will receive updates on the action taken.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop(); // Go back to previous screen
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text(
          'Report Mosquito Larva',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Location Section
                    _buildSectionTitle('📍 Location Information'),
                    const SizedBox(height: 12),
                    _buildLocationCard(),
                    const SizedBox(height: 24),

                    // Photo Section
                    _buildSectionTitle('📸 Larva Photos'),
                    const SizedBox(height: 12),
                    _buildPhotoSection(),
                    const SizedBox(height: 24),

                    // Report Details
                    _buildSectionTitle('📝 Report Details'),
                    const SizedBox(height: 12),
                    _buildReportDetails(),
                    const SizedBox(height: 24),

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _submitReport,
                        style: SharedButtonStyles.primaryButton(),
                        child: _isSubmitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : const Text(
                                'Submit Report',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildLocationCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceAlt),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                _currentPosition != null
                    ? 'Location detected'
                    : 'Location not available',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _addressController,
            decoration: const InputDecoration(
              labelText: 'Address',
              hintText: 'Enter detailed address',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter address';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceAlt),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                onPressed: _takePhoto,
                icon: const Icon(Icons.camera_alt),
                label: const Text('Take Photo'),
                style: SharedButtonStyles.secondaryButton(),
              ),
              ElevatedButton.icon(
                onPressed: _pickFromGallery,
                icon: const Icon(Icons.photo_library),
                label: const Text('Gallery'),
                style: SharedButtonStyles.secondaryButton(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_selectedImages.isNotEmpty) ...[
            const Text(
              'Selected Photos:',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _selectedImages.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.only(right: 8),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            _selectedImages[index],
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () => _removeImage(index),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: AppColors.error,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ] else ...[
            const Text(
              'No photos selected. Please take photos of the mosquito larva.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildReportDetails() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceAlt),
      ),
      child: Column(
        children: [
          // Water Source
          DropdownButtonFormField<String>(
            value: _selectedWaterSource,
            decoration: const InputDecoration(
              labelText: 'Water Source',
              border: OutlineInputBorder(),
            ),
            items: _waterSources.map((source) {
              return DropdownMenuItem(
                value: source,
                child: Text(source),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedWaterSource = value!;
              });
            },
          ),
          const SizedBox(height: 16),

          // Water Condition
          DropdownButtonFormField<String>(
            value: _selectedWaterCondition,
            decoration: const InputDecoration(
              labelText: 'Water Condition',
              border: OutlineInputBorder(),
            ),
            items: _waterConditions.map((condition) {
              return DropdownMenuItem(
                value: condition,
                child: Text(condition),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedWaterCondition = value!;
              });
            },
          ),
          const SizedBox(height: 16),

          // Larva Count
          TextFormField(
            controller: _larvaCountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Number of Larva',
              hintText: 'Enter estimated count',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter larva count';
              }
              if (int.tryParse(value) == null) {
                return 'Please enter a valid number';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Urgency Level
          DropdownButtonFormField<String>(
            value: _selectedUrgency,
            decoration: const InputDecoration(
              labelText: 'Urgency Level',
              border: OutlineInputBorder(),
            ),
            items: _urgencyLevels.map((urgency) {
              return DropdownMenuItem(
                value: urgency,
                child: Text(urgency.toUpperCase()),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedUrgency = value!;
              });
            },
          ),
          const SizedBox(height: 16),

          // Description
          TextFormField(
            controller: _descriptionController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Additional Details',
              hintText: 'Describe the situation...',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }
}
