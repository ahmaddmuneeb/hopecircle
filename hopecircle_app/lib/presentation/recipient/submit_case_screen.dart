import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/validators.dart';
import '../../providers/case_provider.dart';
import '../shared/widgets/custom_button.dart';
import '../shared/widgets/custom_text_field.dart';

class SubmitCaseScreen extends ConsumerStatefulWidget {
  const SubmitCaseScreen({super.key});

  @override
  ConsumerState<SubmitCaseScreen> createState() => _SubmitCaseScreenState();
}

class _SubmitCaseScreenState extends ConsumerState<SubmitCaseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  String? _selectedCategory;
  File? _profilePhoto;
  List<File> _documents = [];
  bool _loading = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickProfilePhoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked != null) setState(() => _profilePhoto = File(picked.path));
  }

  Future<void> _pickDocuments() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      allowMultiple: true,
    );
    if (result != null) {
      setState(() {
        _documents.addAll(result.files.map((f) => File(f.path!)));
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      AppHelpers.showSnackBar(context, 'Please select a category', isError: true);
      return;
    }
    if (_documents.isEmpty) {
      AppHelpers.showSnackBar(context, 'Please upload at least one document', isError: true);
      return;
    }

    setState(() => _loading = true);
    try {
      await ref.read(caseNotifierProvider.notifier).submitCase(
            title: _titleCtrl.text.trim(),
            description: _descCtrl.text.trim(),
            category: _selectedCategory!,
            amountNeeded: double.parse(_amountCtrl.text),
            documents: _documents,
            profilePhoto: _profilePhoto,
          );

      if (!mounted) return;
      _showSuccessDialog();
    } catch (e) {
      if (mounted) {
        AppHelpers.showSnackBar(context, 'Submission failed. Please try again.', isError: true);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome, color: AppColors.primary, size: 40),
            ),
            const SizedBox(height: 16),
            const Text('Case Submitted!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text(
              'Your case is being analyzed by our AI system. You will be notified once it is reviewed by the admin.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, height: 1.5),
            ),
          ],
        ),
        actions: [
          PrimaryButton(
            label: 'Go to Dashboard',
            onPressed: () {
              Navigator.pop(context);
              context.go('/recipient');
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Submit Your Case')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info Banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.info.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.info.withOpacity(0.3)),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.auto_awesome, color: AppColors.info, size: 20),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Your documents will be analyzed by our AI system to verify your case before it reaches donors. This ensures fairness and trust.',
                        style: TextStyle(fontSize: 13, color: AppColors.info, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Profile photo
              const Text('Profile Photo',
                  style: TextStyle(fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pickProfilePhoto,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border, width: 2),
                    image: _profilePhoto != null
                        ? DecorationImage(
                            image: FileImage(_profilePhoto!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: _profilePhoto == null
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo, color: AppColors.textHint, size: 28),
                            SizedBox(height: 4),
                            Text('Add Photo', style: TextStyle(fontSize: 10, color: AppColors.textHint)),
                          ],
                        )
                      : null,
                ),
              ),

              const SizedBox(height: 20),

              AppTextField(
                label: 'Case Title',
                hint: 'e.g. Medical Emergency for My Mother',
                controller: _titleCtrl,
                validator: (v) => Validators.minLength(v, 10, 'Case title'),
              ),
              const SizedBox(height: 16),

              // Category dropdown
              const Text('Category',
                  style: TextStyle(fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  hintText: 'Select a category',
                ),
                items: AppStrings.caseCategories
                    .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedCategory = v),
                validator: (v) => v == null ? 'Please select a category' : null,
              ),
              const SizedBox(height: 16),

              AppTextField(
                label: 'Amount Needed (PKR)',
                hint: 'e.g. 50000',
                controller: _amountCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                prefixIcon: const Icon(Icons.currency_rupee),
                validator: (v) => Validators.amount(v, min: 1000),
              ),
              const SizedBox(height: 16),

              AppTextField(
                label: 'Describe Your Situation',
                hint: 'Explain your situation in detail. Include what happened, who is affected, and how the donation will help...',
                controller: _descCtrl,
                maxLines: 5,
                validator: (v) => Validators.minLength(v, 50, 'Description'),
              ),

              const SizedBox(height: 24),

              const Text('Supporting Documents',
                  style: TextStyle(fontWeight: FontWeight.w500)),
              const SizedBox(height: 4),
              const Text(
                'Upload medical reports, utility bills, income proof, or any relevant documents (PDF, JPG, PNG)',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 10),

              if (_documents.isNotEmpty) ...[
                ..._documents.asMap().entries.map((e) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.insert_drive_file, color: AppColors.primary, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              e.value.path.split('/').last,
                              style: const TextStyle(fontSize: 13),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 18, color: AppColors.error),
                            onPressed: () => setState(() => _documents.removeAt(e.key)),
                          ),
                        ],
                      ),
                    )),
                const SizedBox(height: 8),
              ],

              OutlinedButton.icon(
                onPressed: _pickDocuments,
                icon: const Icon(Icons.upload_file),
                label: const Text('Upload Documents'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),

              const SizedBox(height: 32),

              PrimaryButton(
                label: _loading ? 'Submitting...' : 'Submit Case for AI Review',
                onPressed: _submit,
                isLoading: _loading,
                icon: const Icon(Icons.auto_awesome, color: Colors.white, size: 18),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
