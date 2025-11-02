import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/core/constants/ui_constants.dart';
import 'package:identity_demo/core/widgets/hodler_action_button.dart';
import '../../../core/widgets/content_wrapper.dart';
import '../../../core/widgets/page_wrapper.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/responsive_max_width.dart';
import '../../auth/application/auth_bloc.dart';
import '../../auth/application/auth_event.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late SettingsModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = SettingsModel();

    _model.enableTwoFactorAuthentication = true;
    _model.UseBiometricsLock = true;
    _model.textController1 = TextEditingController();
    _model.textFieldFocusNode1 = FocusNode();

    _model.textController2 = TextEditingController();
    _model.textFieldFocusNode2 = FocusNode();

    _model.textController3 = TextEditingController();
    _model.textFieldFocusNode3 = FocusNode();

    _model.textController4 = TextEditingController();
    _model.textFieldFocusNode4 = FocusNode();

    _model.textController5 = TextEditingController();
    _model.textFieldFocusNode5 = FocusNode();

    _model.textController6 = TextEditingController();
    _model.textFieldFocusNode6 = FocusNode();

    _model.switchValue3 = true;
    _model.switchValue4 = true;
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageWrapper(
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: Scaffold(
          key: scaffoldKey,
          body: SingleChildScrollView(
            child: Center(
              child: ResponsiveMaxWidth(
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    _buildUserProfileSection(context),
                    Gaps.gap24,
                    _buildDisplayPreferencesSection(context),
                    Gaps.gap24,
                    // TODO: Implement Account Security Settings
                    // _buildAccountSettingsSection(context),
                    Gaps.gap24,
                    HodlerActionButton(
                      text: 'Logout',
                      icon: Icons.logout,
                      onPressed: _onLogout,
                    ),
                    HodlerActionButton(
                      text: 'Change Password',
                      icon: Icons.lock_outlined,
                      onPressed: _onChangePassword,
                    ),
                    HodlerActionButton(
                      text: 'Delete Account',
                      icon: Icons.delete_outline,
                      onPressed: _onDeleteAccount,
                      isDestructive: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onLogout() => context.read<AuthBloc>().add(LogoutEvent());

  void _onDeleteAccount() => print('Delete Account Pressed');

  void _onChangePassword() => print('Change Password Pressed');

  // User Profile Section
  Widget _buildUserProfileSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: UiConstants.spacingLg),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          // color: Colors.white,
          borderRadius: BorderRadius.circular(UiConstants.radiusMd),
        ),
        child: Padding(
          padding: const EdgeInsets.all(UiConstants.spacingLg),
          child: Row(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: const Color(0x4D18AA99),
                  borderRadius: BorderRadius.circular(40),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(40),
                  child: Image.network(
                    'https://images.unsplash.com/photo-1579591919791-0e3737ae3808?w=800&h=800',
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Gaps.gapW16,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sarah Anderson',
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontSize: 24,
                                fontWeight: FontWeight.normal,
                              ),
                    ),
                    Gaps.gap8,
                    Text(
                      'sarah.anderson@email.com',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Display Preferences Section
  Widget _buildDisplayPreferencesSection(BuildContext context) {
    return ContentWrapper(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Display Preferences',
            icon: Icons.display_settings,
          ),
          Gaps.gap16,
          _buildSettingDropDownItem(
            context,
            icon: Icons.attach_money,
            title: 'Currency',
            value: 'USD',
          ),
          Gaps.gap16,
          _buildSettingDropDownItem(
            context,
            icon: Icons.language,
            title: 'Language',
            value: 'English (US)',
          ),
          Gaps.gap16,
          _buildSettingDropDownItem(
            context,
            icon: Icons.public,
            title: 'Country/Region',
            value: 'United States',
          ),
          Gaps.gap16,
          _buildSwitchSetting(
            context,
            title: 'Dark Mode',
            subtitle: 'Change the app theme',
            value: true,
            onChanged: (value) {
              print('Dark Mode Switched');
            },
            icon: Icons.dark_mode,
          ),
        ],
      ),
    );
  }

  // Account Settings Section
  Widget _buildAccountSettingsSection(BuildContext context) {
    return ContentWrapper(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
              title: 'Account Settings', icon: Icons.manage_accounts),
          Gaps.gap16,
          _buildSwitchSetting(
            context,
            title: 'Two-Factor Authentication',
            subtitle: 'Add an extra layer of security',
            value: _model.enableTwoFactorAuthentication!,
            onChanged: (value) {
              setState(() {
                _model.enableTwoFactorAuthentication = value;
              });
            },
            icon: Icons.lock_outline,
          ),
          Gaps.gap16,
          _buildSwitchSetting(
            context,
            title: 'Use Biometrics Lock',
            subtitle: 'Add an extra layer of security',
            value: _model.UseBiometricsLock!,
            onChanged: (value) {
              setState(() {
                _model.UseBiometricsLock = value;
              });
            },
            icon: Icons.fingerprint,
          ),
        ],
      ),
    );
  }

  // Reusable Widgets
  Widget _buildSettingDropDownItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      width: double.infinity,
      height: UiConstants.inputHeight + 10, // keep slightly taller than inputs
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(UiConstants.radiusSm),
        border: Border.all(
          color: Theme.of(context).colorScheme.tertiary,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: UiConstants.iconSizeLg,
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
            Row(
              children: [
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: UiConstants.iconSizeLg,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchSetting(
    BuildContext context, {
    required String title,
    String? subtitle,
    required bool value,
    IconData? icon,
    required Function(bool) onChanged,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            if (icon != null)
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: UiConstants.spacingSm),
                child: Icon(icon, size: UiConstants.iconSizeLg),
              ),
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: UiConstants.spacingSm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: 16,
                        ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                ],
              ),
            ),
          ],
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: Theme.of(context).chipTheme.selectedColor,
          activeTrackColor: Theme.of(context).chipTheme.secondarySelectedColor,
          inactiveTrackColor: Theme.of(context).chipTheme.disabledColor,
          inactiveThumbColor: Theme.of(context).chipTheme.disabledColor,
        ),
      ],
    );
  }
}

class SettingsModel {
  bool? enableTwoFactorAuthentication;
  bool? UseBiometricsLock;
  bool? switchValue3;
  bool? switchValue4;
  TextEditingController? textController1;
  FocusNode? textFieldFocusNode1;
  TextEditingController? textController2;
  FocusNode? textFieldFocusNode2;
  TextEditingController? textController3;
  FocusNode? textFieldFocusNode3;
  TextEditingController? textController4;
  FocusNode? textFieldFocusNode4;
  TextEditingController? textController5;
  FocusNode? textFieldFocusNode5;
  TextEditingController? textController6;
  FocusNode? textFieldFocusNode6;
  bool passwordVisibility1 = false;
  bool passwordVisibility2 = false;
  bool passwordVisibility3 = false;

  void dispose() {
    textController1?.dispose();
    textFieldFocusNode1?.dispose();
    textController2?.dispose();
    textFieldFocusNode2?.dispose();
    textController3?.dispose();
    textFieldFocusNode3?.dispose();
    textController4?.dispose();
    textFieldFocusNode4?.dispose();
    textController5?.dispose();
    textFieldFocusNode5?.dispose();
    textController6?.dispose();
    textFieldFocusNode6?.dispose();
  }
}
