import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/auth_provider.dart';
import '../blocs/auth/auth_state.dart'
    as auth_state; // Alias to avoid confusion
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../../core/utils/app_toast.dart';
import '../../core/utils/validators.dart';
import '../../l10n/app_localizations.dart';

class ProfileEditScreen extends ConsumerStatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  ConsumerState<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends ConsumerState<ProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  File? _imageFile;
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final asyncState = ref.read(authProvider);
    final state = asyncState.valueOrNull;
    final user = state is auth_state.Authenticated ? state.user : null;

    _nameController = TextEditingController(text: user?.name ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(source: source);
      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });
      }
    } catch (e) {
      if (mounted) {
        AppToast.show(context, 'Error picking image: $e');
      }
    }
  }

  void _showImagePickerModal() {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(l10n.gallery),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: Text(l10n.camera),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;

    final name = _nameController.text.trim();
    final asyncState = ref.read(authProvider);
    final state = asyncState.valueOrNull;
    final currentUser = state is auth_state.Authenticated ? state.user : null;

    if (currentUser != null && name == currentUser.name && _imageFile == null) {
      AppToast.show(context, l10n.noChangesToSave);
      return;
    }

    // Call update profile API (here we would use mock or real API)
    // await ref.read(authProvider.notifier).updateProfile(name: name, image: _imageFile);

    // Simulating delay for effect
    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      AppToast.show(context, l10n.profileUpdated);
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final asyncState = ref.watch(authProvider);
    final state = asyncState.valueOrNull;
    final user = state is auth_state.Authenticated ? state.user : null;
    final isLoading = asyncState.isLoading;
    final theme = Theme.of(context);

    // Use first letter of name for avatar if no image
    final initials =
        user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : '?';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(l10n.editProfile),
        backgroundColor: theme.appBarTheme.backgroundColor,
        iconTheme: theme.iconTheme,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                      backgroundImage:
                          _imageFile != null ? FileImage(_imageFile!) : null,
                      child: _imageFile == null
                          ? Text(
                              initials,
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            )
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: _showImagePickerModal,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: theme.scaffoldBackgroundColor, width: 2),
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (user != null)
                Text(
                  user.email,
                  style: TextStyle(
                    color: theme.colorScheme.secondary,
                    fontSize: 14,
                  ),
                ),
              const SizedBox(height: 32),
              AppTextField(
                controller: _nameController,
                label: l10n.fullName,
                hintText: l10n.enterName,
                validator: AppValidators.name,
                prefixIcon: const Icon(Icons.person_outline),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _emailController,
                label: l10n.emailAddress,
                hintText: l10n.enterEmail,
                readOnly: true,
                prefixIcon: const Icon(Icons.email_outlined),
              ),
              const SizedBox(height: 32),
              AppButton(
                text: l10n.saveChanges,
                onPressed: _handleSave,
                isLoading: isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
