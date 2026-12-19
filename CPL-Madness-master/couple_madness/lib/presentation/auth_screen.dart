import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/language_picker_dialog.dart';

enum _AuthStep { phone, otp, profile }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  static const List<(String code, String label)> _countryCodes = [
    ('+91', 'IN (+91)'),
    ('+1', 'US (+1)'),
    ('+44', 'UK (+44)'),
    ('+61', 'AU (+61)'),
    ('+971', 'AE (+971)'),
    ('+65', 'SG (+65)'),
    ('+49', 'DE (+49)'),
    ('+33', 'FR (+33)'),
    ('+81', 'JP (+81)'),
  ];

  static const List<String> _statusPresets = [
    '💕 Living our love story',
    '☕ Available',
    '✨ Making memories',
    '🌙 Missing you',
  ];

  static const Color _cardBg = Colors.white;
  static const Color _pageBg = Color(0xFFFDF8F8);
  static const Color _inputBg = Color(0xFFFAFAFA);
  static const Color _inputBorder = Color(0xFFE0E0E0);
  static const Color _iconMuted = Color(0xFF9E9E9E);
  static const Color _labelText = Color(0xFF6B7280);
  static const Color _bodyDark = Color(0xFF1A1A2E);
  static const Color _primaryRed = Color(0xFFE8445A);
  static const Color _demoPurple = Color(0xFF9B59B6);
  static const Color _errorRed = Color(0xFFE74C3C);

  _AuthStep _step = _AuthStep.phone;

  // Step 1: Phone
  String _countryCode = '+91';
  final _phoneController = TextEditingController();
  String _phoneError = '';
  bool _isSendingOtp = false;

  // Step 2: OTP
  final List<TextEditingController> _otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());
  String _generatedOtp = '';
  int _resendSeconds = 30;
  Timer? _resendTimer;
  String _otpError = '';
  bool _isVerifyingOtp = false;

  // Step 3: Profile Setup
  final ImagePicker _picker = ImagePicker();
  Uint8List? _avatarBytes;
  String _returningAvatarUrl = '';
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _statusController =
      TextEditingController(text: '💕 Living our love story');
  bool _usernameEdited = false;
  String _dob = '';
  String _gender = 'male';
  String _profileError = '';
  bool _isSavingProfile = false;

  String get _fullPhone => '$_countryCode ${_phoneController.text.trim()}'.trim();

  @override
  void initState() {
    super.initState();
    for (final node in _otpFocusNodes) {
      node.addListener(() {
        if (mounted) setState(() {});
      });
    }
    _statusController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _phoneController.dispose();
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final f in _otpFocusNodes) {
      f.dispose();
    }
    _nameController.dispose();
    _usernameController.dispose();
    _statusController.dispose();
    super.dispose();
  }

  String _digitsOnly(String raw) => raw.replaceAll(RegExp(r'\D'), '');

  void _startOtpCountdown() {
    _resendTimer?.cancel();
    setState(() => _resendSeconds = 30);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds -= 1);
      }
    });
  }

  void _issueOtp(AppState appState) {
    final code = (100000 + Random().nextInt(900000)).toString();
    for (final c in _otpControllers) {
      c.clear();
    }
    setState(() {
      _generatedOtp = code;
      _otpError = '';
    });
    _startOtpCountdown();
    appState.showToast('Verification code: $code', AppTheme.info);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _otpFocusNodes.first.requestFocus();
    });
  }

  Future<void> _sendOtp(AppState appState) async {
    final digits = _digitsOnly(_phoneController.text);
    if (digits.length < 7 || digits.length > 15) {
      setState(() => _phoneError = context.l10n.phoneValidationError);
      return;
    }
    setState(() {
      _phoneError = '';
      _isSendingOtp = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (!mounted) return;
    setState(() {
      _isSendingOtp = false;
      _step = _AuthStep.otp;
    });
    _issueOtp(appState);
  }

  void _handleOtpChanged(int index, String value) {
    final clean = _digitsOnly(value);
    if (_otpError.isNotEmpty) {
      setState(() => _otpError = '');
    }
    if (clean.length > 1) {
      final sliced = clean.length > 6 ? clean.substring(0, 6) : clean;
      for (int i = 0; i < 6; i++) {
        _otpControllers[i].text = i < sliced.length ? sliced[i] : '';
      }
      final target = (sliced.length - 1).clamp(0, 5);
      _otpFocusNodes[target].requestFocus();
      return;
    }
    if (clean.isEmpty) {
      _otpControllers[index].text = '';
      return;
    }
    _otpControllers[index].text = clean;
    _otpControllers[index].selection = const TextSelection.collapsed(offset: 1);
    if (index < 5) {
      _otpFocusNodes[index + 1].requestFocus();
    } else {
      _otpFocusNodes[index].unfocus();
    }
  }

  void _prepareProfileStep(AppState appState) {
    final enteredDigits = _digitsOnly(_fullPhone);
    final savedDigits = _digitsOnly(appState.user.phone);
    final isReturning = savedDigits.isNotEmpty &&
        (enteredDigits == savedDigits ||
            enteredDigits.endsWith(savedDigits) ||
            savedDigits.endsWith(enteredDigits));

    if (isReturning) {
      _avatarBytes = appState.user.avatarBytes;
      _returningAvatarUrl = appState.user.avatarUrl;
      _nameController.text = appState.user.displayName;
      _usernameController.text = appState.user.username;
      _usernameEdited = appState.user.username.isNotEmpty;
      _dob = appState.user.dob;
      _gender = appState.user.gender == 'female' ? 'female' : 'male';
      _statusController.text = appState.user.statusLine.isNotEmpty
          ? appState.user.statusLine
          : '💕 Living our love story';
    } else {
      _avatarBytes = null;
      _returningAvatarUrl = '';
      _nameController.clear();
      _usernameController.clear();
      _usernameEdited = false;
      _dob = '';
      _gender = 'male';
      _statusController.text = '💕 Living our love story';
    }
    _profileError = '';
  }

  Future<void> _verifyOtp(AppState appState) async {
    final l10n = context.l10n;
    final entered = _otpControllers.map((c) => c.text.trim()).join();
    if (entered.length < 6) {
      setState(() => _otpError = l10n.enterSixDigitCode);
      return;
    }
    if (entered != _generatedOtp && entered != '123456') {
      setState(() => _otpError = l10n.incorrectOtp);
      return;
    }
    setState(() {
      _otpError = '';
      _isVerifyingOtp = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (!mounted) return;
    _resendTimer?.cancel();
    _prepareProfileStep(appState);
    setState(() {
      _isVerifyingOtp = false;
      _step = _AuthStep.profile;
    });
    appState.showToast(l10n.phoneVerifiedToast, AppTheme.success);
  }

  Future<void> _pickAvatar(AppState appState) async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _avatarBytes = bytes;
      });
    } catch (_) {
      if (!mounted) return;
      appState.showToast('Unable to open picture selector.', AppTheme.danger);
    }
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final maxDate = DateTime(now.year - 13, now.month, now.day);
    DateTime initial = DateTime(2000, 1, 1);
    if (_dob.isNotEmpty) {
      final parsed = DateTime.tryParse(_dob);
      if (parsed != null && !parsed.isAfter(maxDate)) {
        initial = parsed;
      }
    } else if (initial.isAfter(maxDate)) {
      initial = maxDate;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1940),
      lastDate: maxDate,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _primaryRed,
              onPrimary: Colors.white,
              onSurface: _bodyDark,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      final formatted =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      setState(() {
        _dob = formatted;
        if (_profileError.isNotEmpty) _profileError = '';
      });
    }
  }

  String _formatDobDisplay(String raw) {
    final dt = DateTime.tryParse(raw);
    if (dt == null) return raw;
    return '${dt.day.toString().padLeft(2, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.year}';
  }

  void _onNameChanged(String val) {
    if (!_usernameEdited) {
      final suggested = val
          .trim()
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
          .replaceAll(RegExp(r'^_+|_+$'), '');
      _usernameController.text = suggested;
    }
  }

  Future<void> _submitProfile(AppState appState) async {
    final l10n = context.l10n;
    final name = _nameController.text.trim();
    final cleanUsername =
        _usernameController.text.trim().replaceAll(RegExp(r'^@+'), '');
    if (name.length < 2) {
      setState(() => _profileError = l10n.enterNameError);
      return;
    }
    if (!RegExp(r'^[a-zA-Z0-9_]{3,}$').hasMatch(cleanUsername)) {
      setState(() => _profileError = l10n.usernameValidationError);
      return;
    }
    if (_dob.isEmpty) {
      setState(() => _profileError = l10n.selectDobError);
      return;
    }

    setState(() {
      _profileError = '';
      _isSavingProfile = true;
    });

    await appState.completePhoneAuth(
      phone: _fullPhone,
      displayName: name,
      username: cleanUsername,
      dob: _dob,
      gender: _gender,
      statusLine: _statusController.text,
      avatarBytes: _avatarBytes,
    );

    if (mounted) {
      setState(() => _isSavingProfile = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final l10n = context.l10n;
    final langOpt = AppLocalizations.optionFor(appState.locale.languageCode);
    final isWide = MediaQuery.of(context).size.width >= 520;

    return Scaffold(
      backgroundColor: _pageBg,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Container(
                    padding: EdgeInsets.all(isWide ? 32 : 24),
                    decoration: BoxDecoration(
                      color: _cardBg,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [
                        BoxShadow(
                          color: Color.fromRGBO(0, 0, 0, 0.08),
                          blurRadius: 32,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Step Progress Indicator Row (matches web exactly)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (_step != _AuthStep.phone)
                              Transform.translate(
                                offset: const Offset(-8, 0),
                                child: InkWell(
                                  onTap: () => setState(() {
                                    _step = _step == _AuthStep.profile
                                        ? _AuthStep.otp
                                        : _AuthStep.phone;
                                  }),
                                  borderRadius: BorderRadius.circular(22),
                                  child: const SizedBox(
                                    width: 44,
                                    height: 44,
                                    child: Icon(
                                      Icons.arrow_back_rounded,
                                      color: _labelText,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              )
                            else
                              const SizedBox(width: 44, height: 24),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [0, 1, 2].map((i) {
                                final current = _step.index;
                                final isCurrent = i == current;
                                final isPastOrActive = i <= current;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 3),
                                  height: 6,
                                  width: isCurrent ? 28 : 16,
                                  decoration: BoxDecoration(
                                    color: isCurrent
                                        ? _primaryRed
                                        : isPastOrActive
                                            ? _primaryRed.withOpacity(0.45)
                                            : const Color(0xFFE5E7EB),
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(width: 44, height: 24),
                          ],
                        ),
                        const SizedBox(height: 24),

                        if (_step == _AuthStep.phone)
                          _buildPhoneStep(appState, l10n),
                        if (_step == _AuthStep.otp)
                          _buildOtpStep(appState, l10n),
                        if (_step == _AuthStep.profile)
                          _buildProfileStep(appState, l10n),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Subtle language switcher floating outside the card (keeps card 1:1 with web)
            Positioned(
              top: 10,
              right: 14,
              child: Material(
                color: Colors.white.withOpacity(0.92),
                borderRadius: BorderRadius.circular(14),
                elevation: 1,
                shadowColor: Colors.black.withOpacity(0.08),
                child: InkWell(
                  onTap: () => showLanguagePickerDialog(context),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.language_rounded,
                            size: 15, color: _primaryRed),
                        const SizedBox(width: 4),
                        Text(
                          langOpt.shortCode,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: _bodyDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoneStep(AppState appState, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(
          child: _MorphingBlobBadge(
            icon: Icons.favorite_rounded,
            iconSize: 36,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.enterPhoneTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            color: _bodyDark,
          ),
        ),
        const SizedBox(height: 6),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Text(
              l10n.enterPhoneSubtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                color: _labelText,
                height: 1.5,
              ),
            ),
          ),
        ),
        const SizedBox(height: 28),
        Text(
          l10n.phoneNumber,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: _labelText,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 116,
              child: DropdownButtonFormField<String>(
                value: _countryCode,
                isExpanded: true,
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: _bodyDark,
                ),
                dropdownColor: Colors.white,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: _inputBg,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                  border: _outlineBorder(_inputBorder),
                  enabledBorder: _outlineBorder(_inputBorder),
                  focusedBorder: _outlineBorder(_primaryRed, width: 1.4),
                ),
                items: _countryCodes
                    .map((item) => DropdownMenuItem<String>(
                          value: item.$1,
                          child: Text(
                            item.$2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: _bodyDark,
                            ),
                          ),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _countryCode = v);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9\s\-()]')),
                ],
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.3,
                  color: _bodyDark,
                ),
                onChanged: (_) {
                  if (_phoneError.isNotEmpty) setState(() => _phoneError = '');
                },
                onSubmitted: (_) => _sendOtp(appState),
                decoration: _inputDeco(
                  '98765 43210',
                  Icons.phone_outlined,
                  verticalPadding: 13,
                ),
              ),
            ),
          ],
        ),
        if (_phoneError.isNotEmpty) ...[
          const SizedBox(height: 12),
          _buildErrorBanner(_phoneError),
        ],
        const SizedBox(height: 18),
        _buildPrimaryButton(
          label: _isSendingOtp ? 'Sending OTP...' : l10n.next,
          onPressed: _isSendingOtp ? null : () => _sendOtp(appState),
        ),
        const SizedBox(height: 10),
        Center(
          child: TextButton(
            onPressed: () => appState.bypassLogin(),
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              foregroundColor: _labelText,
            ),
            child: Text(
              l10n.continueAsDemo,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOtpStep(AppState appState, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(
          child: _MorphingBlobBadge(
            icon: Icons.verified_user_outlined,
            iconSize: 36,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.verifyNumberTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            color: _bodyDark,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.enterCodeSentTo(_fullPhone),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13.5,
            color: _labelText,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: InkWell(
            onTap: () => setState(() => _step = _AuthStep.phone),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Text(
                l10n.wrongNumber,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _primaryRed,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: List.generate(6, (idx) {
            final isFocused = _otpFocusNodes[idx].hasFocus;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: idx < 5 ? 8 : 0),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  height: 52,
                  decoration: BoxDecoration(
                    color: _inputBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isFocused ? _primaryRed : _inputBorder,
                      width: isFocused ? 1.5 : 1,
                    ),
                    boxShadow: isFocused
                        ? [
                            BoxShadow(
                              color: _primaryRed.withOpacity(0.15),
                              blurRadius: 0,
                              spreadRadius: 2.5,
                            ),
                          ]
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: Focus(
                    onKeyEvent: (_, event) {
                      if (event is KeyDownEvent &&
                          event.logicalKey == LogicalKeyboardKey.backspace &&
                          _otpControllers[idx].text.isEmpty &&
                          idx > 0) {
                        _otpFocusNodes[idx - 1].requestFocus();
                        return KeyEventResult.handled;
                      }
                      return KeyEventResult.ignored;
                    },
                    child: TextField(
                      controller: _otpControllers[idx],
                      focusNode: _otpFocusNodes[idx],
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: _bodyDark,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                      decoration: const InputDecoration(
                        counterText: '',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: (v) => _handleOtpChanged(idx, v),
                      onSubmitted: (_) => _verifyOtp(appState),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: _demoPurple.withOpacity(0.07),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _demoPurple.withOpacity(0.20)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.demoSmsCode,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: _labelText,
                ),
              ),
              Text(
                _generatedOtp,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.5,
                  color: _demoPurple,
                ),
              ),
            ],
          ),
        ),
        if (_otpError.isNotEmpty) ...[
          const SizedBox(height: 14),
          _buildErrorBanner(_otpError),
        ],
        const SizedBox(height: 16),
        _buildPrimaryButton(
          label: _isVerifyingOtp ? 'Verifying...' : l10n.verifyAndProceed,
          onPressed: _isVerifyingOtp ? null : () => _verifyOtp(appState),
        ),
        const SizedBox(height: 14),
        Center(
          child: _resendSeconds > 0
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    l10n.resendCodeIn(_resendSeconds),
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: _iconMuted,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                )
              : TextButton(
                  onPressed: () => _issueOtp(appState),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    foregroundColor: _primaryRed,
                  ),
                  child: Text(
                    l10n.resendOtp,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildProfileStep(AppState appState, AppLocalizations l10n) {
    ImageProvider? avatarProvider;
    if (_avatarBytes != null) {
      avatarProvider = MemoryImage(_avatarBytes!);
    } else if (_returningAvatarUrl.isNotEmpty) {
      avatarProvider = NetworkImage(_returningAvatarUrl);
    }

    // Strictly Male / Female only
    final genderOptions = [
      ('male', l10n.male),
      ('female', l10n.female),
    ];

    final currentStatus = _statusController.text;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.profileInfoTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            color: _bodyDark,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.profileInfoSubtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13,
            color: _labelText,
          ),
        ),
        const SizedBox(height: 20),

        // 1. Profile Picture
        Center(
          child: GestureDetector(
            onTap: () => _pickAvatar(appState),
            child: SizedBox(
              width: 96,
              height: 96,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFFDF2F4),
                        border: Border.all(
                          color: _primaryRed.withOpacity(0.25),
                          width: 2,
                        ),
                      ),
                      child: avatarProvider != null
                          ? ClipOval(
                              child: Image(
                                image: avatarProvider,
                                fit: BoxFit.cover,
                              ),
                            )
                          : Icon(
                              Icons.person_outline_rounded,
                              size: 40,
                              color: _primaryRed.withOpacity(0.65),
                            ),
                    ),
                  ),
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: _primaryRed,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.14),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.camera_alt_outlined,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.tapToAddPhoto,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: _iconMuted,
          ),
        ),
        const SizedBox(height: 18),

        // 2. Name
        _buildFieldLabel(l10n.nameLabel),
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.words,
          onChanged: _onNameChanged,
          style: const TextStyle(fontSize: 14, color: _bodyDark),
          decoration: _inputDeco('Arjun Sharma', Icons.person_outline_rounded),
        ),
        const SizedBox(height: 14),

        // 3. @user name
        _buildFieldLabel(l10n.usernameLabel),
        TextField(
          controller: _usernameController,
          style: const TextStyle(fontSize: 14, color: _bodyDark),
          onChanged: (v) {
            _usernameEdited = true;
            final cleaned = v.replaceAll('@', '').replaceAll(' ', '_');
            if (cleaned != v) {
              _usernameController.text = cleaned;
              _usernameController.selection =
                  TextSelection.collapsed(offset: cleaned.length);
            }
          },
          decoration:
              _inputDeco('arjun_sharma', Icons.alternate_email_rounded),
        ),
        const SizedBox(height: 14),

        // 4. Date of Birth
        _buildFieldLabel(l10n.dobLabel),
        InkWell(
          onTap: _pickDob,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: _inputBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _inputBorder),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_outlined,
                    size: 16, color: _iconMuted),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _dob.isEmpty ? 'dd-mm-yyyy' : _formatDobDisplay(_dob),
                    style: TextStyle(
                      fontSize: 14,
                      color: _dob.isEmpty ? _bodyDark : _bodyDark,
                    ),
                  ),
                ),
                const Icon(Icons.calendar_today_outlined,
                    size: 14, color: _bodyDark),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // 5. Gender (strictly Male / Female)
        _buildFieldLabel(l10n.genderLabel, bottomGap: 6),
        Row(
          children: List.generate(genderOptions.length, (i) {
            final opt = genderOptions[i];
            final active = _gender == opt.$1;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i == 0 ? 8 : 0),
                child: Material(
                  color: active ? _primaryRed : _inputBg,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: () => setState(() => _gender = opt.$1),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 42,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: active ? _primaryRed : _inputBorder,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (active) ...[
                            const Icon(Icons.check_rounded,
                                size: 15, color: Colors.white),
                            const SizedBox(width: 5),
                          ],
                          Text(
                            opt.$2,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: active
                                  ? Colors.white
                                  : const Color(0xFF4B5563),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 14),

        // 6. Status
        _buildFieldLabel(l10n.statusLabel),
        TextField(
          controller: _statusController,
          style: const TextStyle(fontSize: 14, color: _bodyDark),
          decoration: _inputDeco(
            '💕 Living our love story',
            Icons.sentiment_satisfied_alt_outlined,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _statusPresets.map((preset) {
            final active = currentStatus == preset;
            return InkWell(
              onTap: () => setState(() => _statusController.text = preset),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: active ? _primaryRed.withOpacity(0.10) : _inputBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: active
                        ? _primaryRed.withOpacity(0.40)
                        : const Color(0xFFE5E7EB),
                  ),
                ),
                child: Text(
                  preset,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: active ? _primaryRed : _labelText,
                  ),
                ),
              ),
            );
          }).toList(),
        ),

        if (_profileError.isNotEmpty) ...[
          const SizedBox(height: 14),
          _buildErrorBanner(_profileError),
        ],
        const SizedBox(height: 18),
        _buildPrimaryButton(
          label: _isSavingProfile ? l10n.savingProfile : l10n.continueLabel,
          onPressed: _isSavingProfile ? null : () => _submitProfile(appState),
        ),
      ],
    );
  }

  Widget _buildFieldLabel(String text, {double bottomGap = 4}) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottomGap),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: _labelText,
        ),
      ),
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: _errorRed.withOpacity(0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _errorRed.withOpacity(0.30)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, size: 16, color: _errorRed),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: _errorRed,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrimaryButton({
    required String label,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryRed,
          disabledBackgroundColor: _primaryRed.withOpacity(0.60),
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  OutlineInputBorder _outlineBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  InputDecoration _inputDeco(
    String hint,
    IconData icon, {
    double verticalPadding = 11,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFF9CA3AF),
        fontWeight: FontWeight.w400,
      ),
      prefixIcon: Icon(icon, size: 17, color: _iconMuted),
      filled: true,
      fillColor: _inputBg,
      isDense: true,
      contentPadding:
          EdgeInsets.symmetric(horizontal: 14, vertical: verticalPadding),
      border: _outlineBorder(_inputBorder),
      enabledBorder: _outlineBorder(_inputBorder),
      focusedBorder: _outlineBorder(_primaryRed, width: 1.4),
    );
  }
}

class _MorphingBlobBadge extends StatefulWidget {
  final IconData icon;
  final double iconSize;

  const _MorphingBlobBadge({
    required this.icon,
    this.iconSize = 36,
  });

  @override
  State<_MorphingBlobBadge> createState() => _MorphingBlobBadgeState();
}

class _MorphingBlobBadgeState extends State<_MorphingBlobBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, child) {
        final t = _controller.value;
        // Smooth morph across the 3 CSS keyframes (0%, 33%, 66%, 100%)
        final double wave = sin(t * 2 * pi);
        final double wave2 = cos(t * 2 * pi);
        final double scale = 1.0 + 0.03 * wave;
        final double angle = 0.06 * wave;

        final tlx = 46.0 + 6.0 * wave;
        final trx = 34.0 - 6.0 * wave;
        final brx = 38.0 + 8.0 * wave2;
        final blx = 42.0 - 8.0 * wave2;

        final tly = 37.0 + 7.0 * wave2;
        final try_ = 43.0 - 7.0 * wave2;
        final bry = 37.0 + 6.0 * wave;
        final bly = 43.0 - 6.0 * wave;

        return Transform.rotate(
          angle: angle,
          child: Transform.scale(
            scale: scale,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFFE8445A),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.elliptical(tlx, tly),
                  topRight: Radius.elliptical(trx, try_),
                  bottomRight: Radius.elliptical(brx, bry),
                  bottomLeft: Radius.elliptical(blx, bly),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color.fromRGBO(232, 68, 90, 0.30),
                    blurRadius: 20,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: child,
            ),
          ),
        );
      },
      child: Icon(
        widget.icon,
        color: Colors.white,
        size: widget.iconSize,
      ),
    );
  }
}
