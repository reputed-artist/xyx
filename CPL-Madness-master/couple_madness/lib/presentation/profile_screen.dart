import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../data/seed_data.dart';
import '../l10n/app_localizations.dart';
import '../models/app_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/language_picker_dialog.dart';
import '../widgets/status_badge.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ImagePicker _picker = ImagePicker();
  final GlobalKey _settingsKey = GlobalKey();

  bool _showPreview = false;
  Uint8List? _previewBytes;
  String? _previewUrl;
  bool _previewIsAvatar = false;

  Future<void> _pickImage(AppState appState, {required bool isAvatar}) async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (isAvatar) {
        appState.updateProfile(avatarBytes: bytes);
      } else {
        appState.updateProfile(coverBytes: bytes);
      }
      if (!mounted) return;
      appState.showToast(context.l10n.photoUpdated, AppTheme.success);
    } catch (_) {
      if (!mounted) return;
      appState.showToast('Unable to open picture selector.', AppTheme.danger);
    }
  }

  InputDecoration _pinInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13.5, color: AppTheme.textMuted),
      counterText: '',
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppTheme.primary),
      ),
    );
  }

  Future<void> _openPinDialog(BuildContext context, AppState appState,
      {required String mode}) async {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    String localError = '';

    await showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.45),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setLocal) => Dialog(
          backgroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        mode == 'enable'
                            ? context.l10n.setPinTitle
                            : mode == 'change'
                                ? context.l10n.changePinTitle
                                : context.l10n.disablePinTitle,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Material(
                        color: const Color(0xFFF5F5F5),
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: () => Navigator.of(ctx).pop(),
                          customBorder: const CircleBorder(),
                          child: const SizedBox(
                            width: 32,
                            height: 32,
                            child: Icon(Icons.close,
                                color: AppTheme.textSecondary, size: 17),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (mode != 'enable') ...[
                    TextField(
                      controller: currentCtrl,
                      keyboardType: TextInputType.number,
                      maxLength: 4,
                      obscureText: true,
                      style: const TextStyle(fontSize: 14),
                      decoration: _pinInputDecoration('Current 4-digit PIN'),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (mode != 'disable') ...[
                    TextField(
                      controller: newCtrl,
                      keyboardType: TextInputType.number,
                      maxLength: 4,
                      obscureText: true,
                      style: const TextStyle(fontSize: 14),
                      decoration: _pinInputDecoration('New 4-digit PIN'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: confirmCtrl,
                      keyboardType: TextInputType.number,
                      maxLength: 4,
                      obscureText: true,
                      style: const TextStyle(fontSize: 14),
                      decoration: _pinInputDecoration('Confirm 4-digit PIN'),
                    ),
                  ],
                  if (localError.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        localError,
                        style: const TextStyle(
                          color: AppTheme.danger,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Material(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            onTap: () => Navigator.of(ctx).pop(),
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Center(
                                child: Text(
                                  context.l10n.cancel,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Material(
                          color: mode == 'disable'
                              ? AppTheme.danger
                              : AppTheme.primary,
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            onTap: () async {
                              final pinRegex = RegExp(r'^\d{4}$');
                              if (mode == 'enable') {
                                if (!pinRegex.hasMatch(newCtrl.text)) {
                                  setLocal(() =>
                                      localError = 'Enter exactly 4 digits.');
                                  return;
                                }
                                if (newCtrl.text != confirmCtrl.text) {
                                  setLocal(() =>
                                      localError = 'PINs do not match.');
                                  return;
                                }
                                await appState.enablePinLock(newCtrl.text);
                                if (ctx.mounted) Navigator.of(ctx).pop();
                              } else if (mode == 'change') {
                                if (!pinRegex.hasMatch(newCtrl.text) ||
                                    newCtrl.text != confirmCtrl.text) {
                                  setLocal(() => localError =
                                      'Enter matching 4-digit new PIN.');
                                  return;
                                }
                                final ok = await appState.changePinLock(
                                    currentCtrl.text, newCtrl.text);
                                if (!ok) {
                                  setLocal(() => localError =
                                      'Current PIN is incorrect.');
                                  return;
                                }
                                if (ctx.mounted) Navigator.of(ctx).pop();
                              } else {
                                final ok = await appState
                                    .disablePinLock(currentCtrl.text);
                                if (!ok) {
                                  setLocal(() => localError =
                                      'Current PIN is incorrect.');
                                  return;
                                }
                                if (ctx.mounted) Navigator.of(ctx).pop();
                              }
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Center(
                                child: Text(
                                  mode == 'disable'
                                      ? context.l10n.disablePin
                                      : context.l10n.savePin,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    currentCtrl.dispose();
    newCtrl.dispose();
    confirmCtrl.dispose();
  }

  void _openAccountActionDialog(
    BuildContext context,
    AppState appState, {
    required bool isDelete,
  }) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.45),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isDelete ? context.l10n.deleteAccount : context.l10n.signOut,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Material(
                      color: const Color(0xFFF5F5F5),
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: () => Navigator.of(ctx).pop(),
                        customBorder: const CircleBorder(),
                        child: const SizedBox(
                          width: 32,
                          height: 32,
                          child: Icon(Icons.close,
                              color: AppTheme.textSecondary, size: 17),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  isDelete
                      ? context.l10n.deleteAccountConfirm
                      : context.l10n.signOutConfirm,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppTheme.textSecondary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Material(
                        color: const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          onTap: () => Navigator.of(ctx).pop(),
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Center(
                              child: Text(
                                context.l10n.cancel,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Material(
                        color: AppTheme.danger,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          onTap: () {
                            Navigator.of(ctx).pop();
                            appState.signOut();
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Center(
                              child: Text(
                                isDelete
                                    ? context.l10n.delete
                                    : context.l10n.signOut,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _suggestedIcon(String name) {
    switch (name) {
      case 'cook':
        return Icons.restaurant_rounded;
      case 'star':
        return Icons.star_outline_rounded;
      case 'mail':
        return Icons.mail_outline_rounded;
      default:
        return Icons.auto_awesome_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final l10n = context.l10n;
    final currentLang = AppLocalizations.optionFor(appState.locale.languageCode);
    final user = appState.user;
    final stats = appState.coupleGameStats;
    final daysTogether = appState.isPartnerConnected
        ? DateTime.now().difference(appState.connectedSinceDate).inDays
        : 0;
    final topInset = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          Column(
            children: [
              // Top Gradient App Bar matching ProfileScreen.tsx
          Container(
            padding: EdgeInsets.only(top: topInset),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primary, AppTheme.primaryDark],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primary.withOpacity(0.18),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: SizedBox(
                  height: 56,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.myProfile,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Material(
                          color: Colors.transparent,
                          shape: const CircleBorder(),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () {
                              final ctx = _settingsKey.currentContext;
                              if (ctx != null) {
                                Scrollable.ensureVisible(
                                  ctx,
                                  duration: const Duration(milliseconds: 350),
                                  curve: Curves.easeOutCubic,
                                );
                              }
                            },
                            child: const SizedBox(
                              width: 36,
                              height: 36,
                              child: Icon(Icons.settings_outlined,
                                  color: Colors.white, size: 22),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 112),
                  children: [
                    // Hero Cover + Centered Overlapping Avatar
                    // Outer height 208 includes the overlapping avatar and camera
                    // button so Flutter hit-testing delivers taps to the camera icon.
                    SizedBox(
                      height: 208,
                      child: Stack(
                        children: [
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            height: 164,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                GestureDetector(
                                  onTap: () => setState(() {
                                    _previewBytes = user.coverBytes;
                                    _previewUrl = user.coverBytes == null ? user.backgroundPictureUrl : null;
                                    _previewIsAvatar = false;
                                    _showPreview = true;
                                  }),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      user.coverBytes != null
                                          ? Image.memory(user.coverBytes!,
                                              fit: BoxFit.cover)
                                          : Image.network(
                                              user.backgroundPictureUrl,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) =>
                                                  Container(
                                                color: AppTheme.primary
                                                    .withOpacity(0.22),
                                              ),
                                            ),
                                      DecoratedBox(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Colors.transparent,
                                              Colors.black.withOpacity(0.32),
                                            ],
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // Compact circular edit cover button (replaces bulky ElevatedButton)
                                Positioned(
                                  right: 12,
                                  bottom: 12,
                                  child: Material(
                                    color: Colors.black.withOpacity(0.55),
                                    shape: CircleBorder(
                                      side: BorderSide(
                                          color: Colors.white.withOpacity(0.9),
                                          width: 1.5),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: InkWell(
                                      onTap: () =>
                                          _pickImage(appState, isAvatar: false),
                                      child: const SizedBox(
                                        width: 32,
                                        height: 32,
                                        child: Icon(Icons.edit_outlined,
                                            color: Colors.white, size: 15),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Centered Avatar (92x92 box contains 88x88 avatar + camera button at exact same offset)
                          Positioned(
                            top: 116,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: SizedBox(
                                width: 92,
                                height: 92,
                                child: Stack(
                                  children: [
                                    Positioned(
                                      left: 2,
                                      top: 2,
                                      child: GestureDetector(
                                        onTap: () => setState(() {
                                            _previewBytes = user.avatarBytes;
                                            _previewUrl = user.avatarBytes == null ? user.avatarUrl : null;
                                            _previewIsAvatar = true;
                                            _showPreview = true;
                                          }),
                                        child: Container(
                                          width: 88,
                                          height: 88,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Colors.white,
                                            border: Border.all(
                                                color: Colors.white, width: 3),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black
                                                    .withOpacity(0.14),
                                                blurRadius: 12,
                                                offset: const Offset(0, 4),
                                              ),
                                            ],
                                          ),
                                          child: CircleAvatar(
                                            radius: 41,
                                            backgroundImage: user.avatarBytes !=
                                                    null
                                                ? MemoryImage(user.avatarBytes!)
                                                : NetworkImage(user.avatarUrl)
                                                    as ImageProvider,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      right: 0,
                                      bottom: 0,
                                      child: Material(
                                        color: Colors.black.withOpacity(0.65),
                                        shape: const CircleBorder(
                                          side: BorderSide(
                                              color: Colors.white, width: 2),
                                        ),
                                        clipBehavior: Clip.antiAlias,
                                        child: InkWell(
                                          onTap: () => _pickImage(appState,
                                              isAvatar: true),
                                          child: const SizedBox(
                                            width: 28,
                                            height: 28,
                                            child: Icon(
                                                Icons.camera_alt_outlined,
                                                color: Colors.white,
                                                size: 13),
                                          ),
                                        ),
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

                    const SizedBox(height: 6),

                    // Centered Profile Bio & Badges
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            user.displayName,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '@${user.username}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.textMuted,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            user.bio,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          // Days Together Gradient Pill
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppTheme.primary, AppTheme.secondary],
                              ),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.primary.withOpacity(0.28),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.favorite_rounded,
                                    color: Colors.white, size: 14),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    appState.isPartnerConnected
                                        ? l10n.daysTogetherSince(daysTogether, appState.connectedSinceLabel)
                                        : l10n.notConnectedYet,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Clickable Lv.X Power Couple Pill
                          Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            child: InkWell(
                              onTap: () =>
                                  appState.navigate(AppRoute.coupleLevel),
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 7),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: AppTheme.secondary.withOpacity(0.25),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Lv.${stats.level} · ${stats.rankTitle}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.secondary,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${stats.compatibilityPercent}% Match',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.success,
                                      ),
                                    ),
                                    const SizedBox(width: 2),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      size: 16,
                                      color: AppTheme.secondary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 3-Column Overview Stats Card matching ProfileScreen.tsx
                          Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 16, horizontal: 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.06),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _IconStatTile(
                                    icon: Icons.photo_outlined,
                                    iconColor: AppTheme.primary,
                                    value: '${appState.moments.length}',
                                    label: l10n.momentsShared,
                                  ),
                                ),
                                Expanded(
                                  child: _IconStatTile(
                                    icon: Icons.favorite_rounded,
                                    iconColor: AppTheme.secondary,
                                    value: '${appState.totalHeartPulses}',
                                    label: l10n.heartPulses,
                                  ),
                                ),
                                Expanded(
                                  child: _IconStatTile(
                                    icon: Icons.calendar_today_rounded,
                                    iconColor: AppTheme.success,
                                    value: '${appState.plans.length}',
                                    label: l10n.plansMade,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 18),
                          Text(
                            l10n.partnerSection,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Partner Quick Card
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.06),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: const BoxDecoration(
                                  border: Border(
                                    left: BorderSide(
                                        color: AppTheme.primary, width: 3),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                Stack(
                                  children: [
                                    CircleAvatar(
                                      radius: 25,
                                      backgroundImage: const NetworkImage(
                                          SeedData.partnerAvatarUrl),
                                      onBackgroundImageError: (_, __) {},
                                    ),
                                    if (appState.isPartnerConnected)
                                      Positioned(
                                        right: 0,
                                        bottom: 0,
                                        child: Container(
                                          width: 13,
                                          height: 13,
                                          decoration: BoxDecoration(
                                            color: AppTheme.success,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                                color: Colors.white, width: 2),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        appState.connectedPartnerName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14.5,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        appState.isPartnerConnected
                                            ? l10n.connectedSince(appState.connectedSinceLabel)
                                            : l10n.disconnected,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                InkWell(
                                  onTap: () =>
                                      appState.navigate(AppRoute.connect),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 7),
                                    decoration: BoxDecoration(
                                      color:
                                          AppTheme.primary.withOpacity(0.10),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      l10n.manage,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.primary,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 18),
                          // App Suggests Header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                l10n.appSuggests,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              InkWell(
                                onTap: appState.shuffleProfileSuggestions,
                                borderRadius: BorderRadius.circular(10),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.refresh_rounded,
                                          size: 15, color: AppTheme.primary),
                                      const SizedBox(width: 4),
                                      Text(
                                        l10n.refresh,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ...appState.profileSuggestions.map(
                            (item) => Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    border: Border(
                                        left: BorderSide(
                                            color: item.color, width: 3)),
                                  ),
                                  child: Row(
                                    children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: item.color.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      _suggestedIcon(item.iconName),
                                      color: item.color,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                item.title,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 13.5,
                                                ),
                                              ),
                                            ),
                                            StatusBadge(
                                                status: item.badgeStatus,
                                                label: item.badgeLabel),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${item.description} (${item.duration})',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  InkWell(
                                    onTap: () => appState
                                        .toggleProfileSuggestion(item.id),
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      width: 34,
                                      height: 34,
                                      decoration: BoxDecoration(
                                        color: (item.isAdded
                                                ? AppTheme.success
                                                : AppTheme.primary)
                                            .withOpacity(0.10),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        item.isAdded
                                            ? Icons.check_rounded
                                            : Icons.add_rounded,
                                        color: item.isAdded
                                            ? AppTheme.success
                                            : AppTheme.primary,
                                        size: 19,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ),
                            ),
                          ),

                          const SizedBox(height: 20),
                          // Settings
                          Text(
                            l10n.settings,
                            key: _settingsKey,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Language Section
                          Padding(
                            padding: const EdgeInsets.only(left: 4, bottom: 8),
                            child: Text(
                              l10n.languageSection,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ),
                          _SettingsCard(
                            children: [
                              InkWell(
                                onTap: () => showLanguagePickerDialog(context),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 13),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          color: AppTheme.secondary
                                              .withOpacity(0.10),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: const Icon(
                                          Icons.language_rounded,
                                          color: AppTheme.secondary,
                                          size: 18,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          l10n.appLanguage,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                            color: AppTheme.textPrimary,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: AppTheme.primary
                                              .withOpacity(0.08),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          currentLang.nativeName,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppTheme.primary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      const Icon(Icons.chevron_right_rounded,
                                          size: 18, color: Color(0xFF9CA3AF)),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // Notifications Section
                          Padding(
                            padding: const EdgeInsets.only(left: 4, bottom: 8),
                            child: Text(
                              l10n.notificationsSection,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ),
                          _SettingsCard(
                            children: [
                              _SettingsToggleRow(
                                icon: Icons.favorite,
                                iconColor: AppTheme.primary,
                                title: l10n.heartPulseAlerts,
                                subtitle: l10n.heartPulseAlertsSub,
                                value: appState.heartNotifs,
                                onChanged: (v) =>
                                    appState.updateSettings(heartNotifs: v),
                              ),
                              _SettingsToggleRow(
                                icon: Icons.calendar_today_outlined,
                                iconColor: AppTheme.success,
                                title: l10n.activityReminders,
                                subtitle: l10n.activityRemindersSub,
                                value: appState.activityNotifs,
                                onChanged: (v) =>
                                    appState.updateSettings(activityNotifs: v),
                              ),
                              _SettingsToggleRow(
                                icon: Icons.camera_alt_outlined,
                                iconColor: AppTheme.secondary,
                                title: l10n.newMomentPosted,
                                subtitle: l10n.newMomentPostedSub,
                                value: appState.momentNotifs,
                                onChanged: (v) =>
                                    appState.updateSettings(momentNotifs: v),
                              ),
                              _SettingsToggleRow(
                                icon: Icons.cake_outlined,
                                iconColor: AppTheme.warning,
                                title: l10n.birthdayReminder,
                                subtitle: l10n.birthdayReminderSub,
                                value: appState.birthdayNotifs,
                                onChanged: (v) =>
                                    appState.updateSettings(birthdayNotifs: v),
                              ),
                              _SettingsToggleRow(
                                icon: Icons.notifications_active_outlined,
                                iconColor: AppTheme.info,
                                title: l10n.activityRequest,
                                subtitle: l10n.activityRequestSub,
                                value: appState.activityRequestNotifs,
                                onChanged: (v) => appState.updateSettings(
                                    activityRequestNotifs: v),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // Privacy & Account Section
                          Padding(
                            padding: const EdgeInsets.only(left: 4, bottom: 8),
                            child: Text(
                              l10n.privacyAccountSection,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ),
                          _SettingsCard(
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color:
                                            AppTheme.primary.withOpacity(0.10),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(
                                        Icons.vpn_key_outlined,
                                        color: AppTheme.primary,
                                        size: 18,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            l10n.pinLockTitle,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: AppTheme.textPrimary,
                                            ),
                                          ),
                                          Text(
                                            appState.pinEnabled
                                                ? l10n.pinLockEnabledSub
                                                : l10n.pinLockDisabledSub,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: AppTheme.textMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Switch.adaptive(
                                      value: appState.pinEnabled,
                                      activeColor: AppTheme.primary,
                                      onChanged: (_) => _openPinDialog(
                                        context,
                                        appState,
                                        mode: appState.pinEnabled
                                            ? 'disable'
                                            : 'enable',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (appState.pinEnabled) ...[
                                _SettingsActionRow(
                                  icon: Icons.lock_outline_rounded,
                                  iconBg: AppTheme.secondary.withOpacity(0.10),
                                  iconColor: AppTheme.secondary,
                                  label: l10n.changePin,
                                  onTap: () => _openPinDialog(
                                    context,
                                    appState,
                                    mode: 'change',
                                  ),
                                ),
                                _SettingsActionRow(
                                  icon: Icons.shield_outlined,
                                  iconBg: AppTheme.success.withOpacity(0.10),
                                  iconColor: AppTheme.success,
                                  label: l10n.lockAppNow,
                                  onTap: appState.lockAppNow,
                                ),
                              ],
                              _SettingsActionRow(
                                icon: Icons.lock_outline_rounded,
                                iconBg: const Color(0xFF2980B9).withOpacity(0.10),
                                iconColor: const Color(0xFF2980B9),
                                label: l10n.changePassword,
                                onTap: () => appState.showToast(
                                  'Password update email sent!',
                                  AppTheme.info,
                                ),
                              ),
                              _SettingsActionRow(
                                icon: Icons.shield_outlined,
                                iconBg: const Color(0xFFF39C12).withOpacity(0.10),
                                iconColor: const Color(0xFFF39C12),
                                label: l10n.privacySettings,
                                onTap: () => appState.showToast(
                                  'All couple moments are private to you & your partner',
                                  AppTheme.info,
                                ),
                              ),
                              _SettingsActionRow(
                                icon: Icons.download_outlined,
                                iconBg: const Color(0xFFF3F4F6),
                                iconColor: const Color(0xFF6B7280),
                                label: l10n.exportData,
                                onTap: () => appState.showToast(
                                  'Export prepared for download!',
                                  AppTheme.success,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // Danger Zone Section
                          Padding(
                            padding: const EdgeInsets.only(left: 4, bottom: 8),
                            child: Text(
                              l10n.dangerZoneSection,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ),
                          _SettingsCard(
                            children: [
                              _SettingsActionRow(
                                icon: Icons.logout_rounded,
                                iconBg: AppTheme.danger.withOpacity(0.10),
                                iconColor: AppTheme.danger,
                                label: l10n.signOut,
                                labelColor: AppTheme.danger,
                                chevronColor: AppTheme.danger.withOpacity(0.50),
                                onTap: () => _openAccountActionDialog(
                                  context,
                                  appState,
                                  isDelete: false,
                                ),
                              ),
                              _SettingsActionRow(
                                icon: Icons.person_off_outlined,
                                iconBg: AppTheme.danger.withOpacity(0.10),
                                iconColor: AppTheme.danger,
                                label: l10n.deleteAccount,
                                labelColor: AppTheme.danger,
                                chevronColor: AppTheme.danger.withOpacity(0.50),
                                onTap: () => _openAccountActionDialog(
                                  context,
                                  appState,
                                  isDelete: true,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 18),
                          Center(
                            child: Text(
                              l10n.footerTagline,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
            ],
          ),
          if (_showPreview)
            Positioned.fill(
              child: Material(
                color: Colors.black,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Center(
                      child: InteractiveViewer(
                        minScale: 0.8,
                        maxScale: 4.0,
                        child: _previewBytes != null
                            ? Image.memory(_previewBytes!, fit: BoxFit.contain)
                            : Image.network(
                                _previewUrl ?? '',
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.broken_image_outlined,
                                  color: Colors.white54,
                                  size: 48,
                                ),
                              ),
                      ),
                    ),
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 12,
                      right: 16,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Material(
                            color: Colors.white.withOpacity(0.2),
                            shape: const CircleBorder(),
                            child: InkWell(
                              onTap: () {
                                final isAv = _previewIsAvatar;
                                setState(() => _showPreview = false);
                                _pickImage(appState, isAvatar: isAv);
                              },
                              customBorder: const CircleBorder(),
                              child: const Padding(
                                padding: EdgeInsets.all(10),
                                child: Icon(Icons.edit_outlined, color: Colors.white, size: 20),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Material(
                            color: Colors.white.withOpacity(0.2),
                            shape: const CircleBorder(),
                            child: InkWell(
                              onTap: () => setState(() => _showPreview = false),
                              customBorder: const CircleBorder(),
                              child: const Padding(
                                padding: EdgeInsets.all(10),
                                child: Icon(Icons.close, color: Colors.white, size: 20),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _IconStatTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _IconStatTile({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: AppTheme.textMuted,
          ),
        ),
      ],
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;

  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    final spaced = <Widget>[];
    for (int i = 0; i < children.length; i++) {
      if (i > 0) {
        spaced.add(const Divider(height: 1, thickness: 1, color: Color(0xFFF3F4F6)));
      }
      spaced.add(children[i]);
    }
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: Colors.transparent,
          child: Column(
            children: spaced,
          ),
        ),
      ),
    );
  }
}

class _SettingsToggleRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsToggleRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.10),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 17),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Switch.adaptive(
              value: value,
              activeColor: AppTheme.primary,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsActionRow extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final Color labelColor;
  final Color chevronColor;
  final VoidCallback onTap;

  const _SettingsActionRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    this.labelColor = AppTheme.textPrimary,
    this.chevronColor = const Color(0xFF9CA3AF),
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 17),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: labelColor,
                ),
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 18, color: chevronColor),
          ],
        ),
      ),
    );
  }
}
