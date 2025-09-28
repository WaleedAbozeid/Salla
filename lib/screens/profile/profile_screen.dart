import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:salla/constants/app_constants.dart';
import 'package:salla/providers/auth_provider.dart';
import 'package:salla/screens/auth/login_screen.dart';
import 'package:salla/services/sample_data_service.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          if (authProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!authProvider.isAuthenticated) {
            return _buildGuestProfile();
          }

          return _buildAuthenticatedProfile(authProvider);
        },
      ),
    );
  }

  Widget _buildGuestProfile() {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            const SizedBox(height: AppSpacing.xxxl),
            
            // Guest icon
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.lightGray,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.person_outline,
                size: 50,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            Text(
              'Welcome to Salla',
              style: TextStyle(
                fontSize: AppTypography.fontSizeXL,
                fontWeight: AppTypography.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: AppSpacing.sm),

            Text(
              'Sign in to access your profile, orders, and more',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppTypography.fontSizeMD,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: AppSpacing.xxxl),

            // Sign in button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                  );
                },
                child: const Text('Sign In'),
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Guest features
            _buildGuestFeatures(),
          ],
        ),
      ),
    );
  }

  Widget _buildAuthenticatedProfile(AuthProvider authProvider) {
    final user = authProvider.user!;

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          children: [
            // Profile header
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  // Profile picture
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: AppColors.white,
                        child: user.photoUrl.isNotEmpty
                            ? ClipOval(
                                child: CachedNetworkImage(
                                  imageUrl: user.photoUrl,
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => const CircularProgressIndicator(),
                                  errorWidget: (context, url, error) => Icon(
                                    Icons.person,
                                    size: 50,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              )
                            : Icon(
                                Icons.person,
                                size: 50,
                                color: AppColors.textSecondary,
                              ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: () {
                            _showEditProfileDialog();
                          },
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.white,
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              size: 16,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // User name
                  Text(
                    user.displayName,
                    style: TextStyle(
                      fontSize: AppTypography.fontSizeXL,
                      fontWeight: AppTypography.bold,
                      color: AppColors.white,
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xs),

                  // User email
                  Text(
                    user.email,
                    style: TextStyle(
                      fontSize: AppTypography.fontSizeMD,
                      color: AppColors.white.withOpacity(0.8),
                    ),
                  ),

                  if (user.phoneNumber.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      user.phoneNumber,
                      style: TextStyle(
                        fontSize: AppTypography.fontSizeMD,
                        color: AppColors.white.withOpacity(0.8),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Profile options
            Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  _buildProfileSection(
                    'Account',
                    [
                      _buildProfileOption(
                        icon: Icons.person_outline,
                        title: 'Personal Information',
                        subtitle: 'Update your profile details',
                        onTap: () => _showEditProfileDialog(),
                      ),
                      _buildProfileOption(
                        icon: Icons.location_on_outlined,
                        title: 'Addresses',
                        subtitle: 'Manage your addresses',
                        onTap: () => _showComingSoon('Addresses'),
                      ),
                      _buildProfileOption(
                        icon: Icons.notifications_outlined,
                        title: 'Notifications',
                        subtitle: 'Manage your notifications',
                        onTap: () => _showComingSoon('Notifications'),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  _buildProfileSection(
                    'Shopping',
                    [
                      _buildProfileOption(
                        icon: Icons.shopping_bag_outlined,
                        title: 'My Orders',
                        subtitle: 'View your order history',
                        onTap: () => _showComingSoon('Orders'),
                      ),
                      _buildProfileOption(
                        icon: Icons.favorite_outline,
                        title: 'Wishlist',
                        subtitle: 'Your saved items',
                        onTap: () => _showComingSoon('Wishlist'),
                      ),
                      _buildProfileOption(
                        icon: Icons.receipt_outlined,
                        title: 'Invoices',
                        subtitle: 'Download your invoices',
                        onTap: () => _showComingSoon('Invoices'),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  _buildProfileSection(
                    'Support',
                    [
                      _buildProfileOption(
                        icon: Icons.help_outline,
                        title: 'Help Center',
                        subtitle: 'Get help and support',
                        onTap: () => _showComingSoon('Help Center'),
                      ),
                      _buildProfileOption(
                        icon: Icons.chat_outlined,
                        title: 'Contact Us',
                        subtitle: 'Get in touch with us',
                        onTap: () => _showComingSoon('Contact Us'),
                      ),
                      _buildProfileOption(
                        icon: Icons.info_outline,
                        title: 'About',
                        subtitle: 'App version and info',
                        onTap: () => _showAboutDialog(),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  _buildProfileSection(
                    'Developer',
                    [
                      _buildProfileOption(
                        icon: Icons.data_object,
                        title: 'Add Sample Data',
                        subtitle: 'Add sample products and categories',
                        onTap: () => _addSampleData(),
                      ),
                      _buildProfileOption(
                        icon: Icons.clear_all,
                        title: 'Clear All Data',
                        subtitle: 'Remove all products and categories',
                        onTap: () => _clearAllData(),
                        isDestructive: true,
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  _buildProfileSection(
                    'Account Actions',
                    [
                      _buildProfileOption(
                        icon: Icons.logout,
                        title: 'Sign Out',
                        subtitle: 'Sign out of your account',
                        onTap: () => _showSignOutDialog(),
                        isDestructive: true,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGuestFeatures() {
    return Column(
      children: [
        _buildProfileSection(
          'Guest Features',
          [
            _buildProfileOption(
              icon: Icons.help_outline,
              title: 'Help Center',
              subtitle: 'Get help and support',
              onTap: () => _showComingSoon('Help Center'),
            ),
            _buildProfileOption(
              icon: Icons.info_outline,
              title: 'About',
              subtitle: 'App version and info',
              onTap: () => _showAboutDialog(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildProfileSection(String title, List<Widget> options) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: AppSpacing.md),
          child: Text(
            title,
            style: TextStyle(
              fontSize: AppTypography.fontSizeLG,
              fontWeight: AppTypography.semiBold,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppBorderRadius.lg),
            boxShadow: AppShadows.small,
          ),
          child: Column(
            children: options,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDestructive ? AppColors.error : AppColors.primary,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: AppTypography.fontSizeMD,
          fontWeight: AppTypography.medium,
          color: isDestructive ? AppColors.error : AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: AppTypography.fontSizeSM,
          color: AppColors.textSecondary,
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: AppColors.textSecondary,
      ),
      onTap: onTap,
    );
  }

  void _showEditProfileDialog() {
    showDialog(
      context: context,
      builder: (context) => _EditProfileDialog(),
    );
  }

  void _showSignOutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              authProvider.signOut();
              Navigator.of(context).pop();
            },
            child: Text(
              'Sign Out',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  void _showComingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature feature coming soon!'),
        backgroundColor: AppColors.warning,
      ),
    );
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: AppConstants.appName,
      applicationVersion: AppConstants.appVersion,
      applicationIcon: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(AppBorderRadius.lg),
        ),
        child: const Icon(
          Icons.shopping_bag,
          color: AppColors.white,
          size: 30,
        ),
      ),
      children: [
        const Text('A modern shopping app for fashion and lifestyle products.'),
      ],
    );
  }

  void _addSampleData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Sample Data'),
        content: const Text('This will add sample products and categories to the app. Continue?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              _showLoadingDialog('Adding sample data...');
              
              try {
                final sampleDataService = SampleDataService();
                await sampleDataService.addSampleProducts();
                await sampleDataService.addSampleCategories();
                
                if (mounted) {
                  Navigator.of(context).pop(); // Close loading dialog
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Sample data added successfully!'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  Navigator.of(context).pop(); // Close loading dialog
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error adding sample data: $e'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _clearAllData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text('This will remove all products and categories. This action cannot be undone. Continue?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              _showLoadingDialog('Clearing data...');
              
              try {
                final sampleDataService = SampleDataService();
                await sampleDataService.clearAllProducts();
                await sampleDataService.clearAllCategories();
                
                if (mounted) {
                  Navigator.of(context).pop(); // Close loading dialog
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('All data cleared successfully!'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  Navigator.of(context).pop(); // Close loading dialog
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error clearing data: $e'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              }
            },
            child: Text(
              'Clear',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  void _showLoadingDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: AppSpacing.md),
            Text(message),
          ],
        ),
      ),
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.user != null) {
      _nameController.text = authProvider.user!.displayName;
      _phoneController.text = authProvider.user!.phoneNumber;
      _addressController.text = authProvider.user!.address;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Profile'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                prefixIcon: Icon(Icons.person),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your name';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                prefixIcon: Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Address',
                prefixIcon: Icon(Icons.location_on),
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () async {
            if (_formKey.currentState!.validate()) {
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              await authProvider.updateProfile(
                displayName: _nameController.text.trim(),
                phoneNumber: _phoneController.text.trim(),
                address: _addressController.text.trim(),
              );
              if (mounted) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Profile updated successfully'),
                    backgroundColor: AppColors.success,
                  ),
                );
              }
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
