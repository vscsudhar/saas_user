import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'user_profile_viewmodel.dart';

class UserProfileView extends StackedView<UserProfileViewModel> {
  const UserProfileView({Key? key}) : super(key: key);

  @override
  Widget builder(
    BuildContext context,
    UserProfileViewModel viewModel,
    Widget? child,
  ) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 800;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'My Account Settings',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Manage your personal account credentials and security settings',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Card(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Edit Profile Details',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 24),
                          TextField(
                            controller: TextEditingController(
                                text: viewModel.name)
                              ..selection = TextSelection.fromPosition(
                                  TextPosition(offset: viewModel.name.length)),
                            decoration: const InputDecoration(
                              labelText: 'Full Name',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            onChanged: (val) =>
                                viewModel.updateField('name', val),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: TextEditingController(
                                text: viewModel.email)
                              ..selection = TextSelection.fromPosition(
                                  TextPosition(offset: viewModel.email.length)),
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              labelText: 'Email Address',
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                            onChanged: (val) =>
                                viewModel.updateField('email', val),
                          ),
                          const SizedBox(height: 24),
                          if (viewModel.profileErrorMessage != null) ...[
                            Text(
                              viewModel.profileErrorMessage!,
                              style: const TextStyle(color: Colors.redAccent),
                            ),
                            const SizedBox(height: 12),
                          ],
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: viewModel.isSavingProfile
                                  ? null
                                  : viewModel.saveProfile,
                              child: viewModel.isSavingProfile
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text('UPDATE PROFILE'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Card(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Change Password',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 24),
                          TextField(
                            controller: TextEditingController(
                                text: viewModel.oldPassword)
                              ..selection = TextSelection.fromPosition(
                                  TextPosition(
                                      offset: viewModel.oldPassword.length)),
                            obscureText: true,
                            decoration: const InputDecoration(
                              labelText: 'Current Password',
                              prefixIcon: Icon(Icons.lock_outline),
                            ),
                            onChanged: (val) =>
                                viewModel.updateField('oldPassword', val),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: TextEditingController(
                                text: viewModel.newPassword)
                              ..selection = TextSelection.fromPosition(
                                  TextPosition(
                                      offset: viewModel.newPassword.length)),
                            obscureText: true,
                            decoration: const InputDecoration(
                              labelText: 'New Password',
                              prefixIcon: Icon(Icons.vpn_key_outlined),
                            ),
                            onChanged: (val) =>
                                viewModel.updateField('newPassword', val),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: TextEditingController(
                                text: viewModel.confirmPassword)
                              ..selection = TextSelection.fromPosition(
                                  TextPosition(
                                      offset:
                                          viewModel.confirmPassword.length)),
                            obscureText: true,
                            decoration: const InputDecoration(
                              labelText: 'Confirm Password',
                              prefixIcon: Icon(Icons.vpn_key_outlined),
                            ),
                            onChanged: (val) =>
                                viewModel.updateField('confirmPassword', val),
                          ),
                          const SizedBox(height: 24),
                          if (viewModel.passwordErrorMessage != null) ...[
                            Text(
                              viewModel.passwordErrorMessage!,
                              style: const TextStyle(color: Colors.redAccent),
                            ),
                            const SizedBox(height: 12),
                          ],
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: viewModel.isSavingPassword
                                  ? null
                                  : viewModel.changePassword,
                              child: viewModel.isSavingPassword
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text('CHANGE PASSWORD'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  UserProfileViewModel viewModelBuilder(BuildContext context) =>
      UserProfileViewModel()..init();

  @override
  void onViewModelReady(UserProfileViewModel viewModel) {
    viewModel.init();
  }
}
