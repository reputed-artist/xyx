import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

enum _AuthStep { phone, otp, profile }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  static const List<(String code, String label)> _countryCodes = [
    ('+91', 'IN +91'),
    ('+1', 'US +1'),
    ('+44', 'UK +44'),
    ('+61', 'AU +61'),
    ('+971', 'AE +971'),
    ('+65', 'SG +65'),
    ('+49', 'DE +49'),
    ('+33', 'FR +33'),
    ('+81', 'JP +81'),
  ];

  static const List<String> _statusPresets = [
    '💕 Living our love story',
    '☕ Available',
    '✨ Making memories',
    '🌙 Missing you',
  ];

  static const List<(String value, String label)> _genderOptions = [
    ('male', 'Male'),
    ('female', 'Female'),
  ];

  _AuthStep _step = _AuthStep.phone;

  // Step 1: Phone
  String _countryCode = '+91';
  final _phoneController = TextEditingController();
  String _phoneError = '';

  // Step 2: OTP
  final List<TextEditingController> _otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());
  String _generatedOtp = '';
  int _resendSeconds = 30;
  Timer? _resendTimer;
  String _otpError = '';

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

  void _sendOtp(AppState appState) {
    final digits = _digitsOnly(_phoneController.text);
    if (digits.length < 7 || digits.length > 15) {
      setState(() => _phoneError = 'Enter a valid phone number (7–15 digits).');
      return;
    }
    setState(() {
      _phoneError = '';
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
      for (int i = 0; i < 6; i++) {
        _otpControllers[i].text = i < clean.length ? clean[i] : '';
      }
      final target = clean.length >= 6 ? 5 : clean.length;
      _otpFocusNodes[target].requestFocus();
      return;
    }
    if (clean.isEmpty) {
      _otpControllers[index].text = '';
      if (index > 0) {
        _otpFocusNodes[index - 1].requestFocus();
      }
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

  void _verifyOtp(AppState appState) {
    final entered = _otpControllers.map((c) => c.text.trim()).join();
    if (entered.length < 6) {
      setState(() => _otpError = 'Enter the 6-digit verification code.');
      return;
    }
    if (entered != _generatedOtp && entered != '123456') {
      setState(() => _otpError = 'Incorrect OTP code. Please try again.');
      return;
    }
    _resendTimer?.cancel();
    _prepareProfileStep(appState);
    setState(() {
      _otpError = '';
      _step = _AuthStep.profile;
    });
    appState.showToast('Phone number verified!', AppTheme.success);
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
              primary: AppTheme.primary,
              onPrimary: Colors.white,
              onSurface: AppTheme.textPrimary,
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
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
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
    final name = _nameController.text.trim();
    final cleanUsername =
        _usernameController.text.trim().replaceAll(RegExp(r'^@+'), '');
    if (name.length < 2) {
      setState(() => _profileError = 'Please enter your name.');
      return;
    }
    if (!RegExp(r'^[a-zA-Z0-9_]{3,}$').hasMatch(cleanUsername)) {
      setState(() => _profileError =
          'Username must be 3+ letters, numbers, or underscores.');
      return;
    }
    if (_dob.isEmpty) {
      setState(() => _profileError = 'Please select your date of birth.');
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
    final appState = context.read<AppState>();

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withOpacity(0.10),
                      blurRadius: 28,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Step indicator + Back button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (_step != _AuthStep.phone)
                          InkWell(
                            onTap: () => setState(() {
                              _step = _step == _AuthStep.profile
                                  ? _AuthStep.otp
                                  : _AuthStep.phone;
                            }),
                            borderRadius: BorderRadius.circular(20),
                            child: const SizedBox(
                              width: 40,
                              height: 40,
                              child: Icon(Icons.arrow_back_rounded,
                                  color: AppTheme.textSecondary, size: 21),
                            ),
                          )
                        else
                          const SizedBox(width: 40, height: 40),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [0, 1, 2].map((i) {
                            final current = _step.index;
                            final isCurrent = i == current;
                            final isPastOrActive = i <= current;
                            return Container(
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              height: 6,
                              width: isCurrent ? 26 : 14,
                              decoration: BoxDecoration(
                                color: isCurrent
                                    ? AppTheme.primary
                                    : isPastOrActive
                                        ? AppTheme.primary.withOpacity(0.45)
                                        : const Color(0xFFE5E7EB),
                                borderRadius: BorderRadius.circular(6),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(width: 40, height: 40),
                      ],
                    ),
                    const SizedBox(height: 12),

                    if (_step == _AuthStep.phone) _buildPhoneStep(appState),
                    if (_step == _AuthStep.otp) _buildOtpStep(appState),
                    if (_step == _AuthStep.profile) _buildProfileStep(appState),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneStep(AppState appState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primary, AppTheme.secondary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Icon(Icons.favorite, color: Colors.white, size: 34),
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Enter your phone number',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'CoupleMadness will send an SMS code to verify your phone number.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            color: AppTheme.textSecondary,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'Phone number',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 110,
              child: DropdownButtonFormField<String>(
                value: _countryCode,
                isExpanded: true,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppTheme.background,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: _countryCodes
                    .map((item) => DropdownMenuItem<String>(
                          value: item.$1,
                          child: Text(
                            item.$2,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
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
                onChanged: (_) {
                  if (_phoneError.isNotEmpty) setState(() => _phoneError = '');
                },
                decoration: _inputDeco('98765 43210', Icons.phone_outlined),
              ),
            ),
          ],
        ),
        if (_phoneError.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            _phoneError,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.danger,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        const SizedBox(height: 18),
        ElevatedButton(
          onPressed: () => _sendOtp(appState),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: const Text(
            'Next',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => appState.bypassLogin(),
          child: const Text(
            'Continue as Demo User',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOtpStep(AppState appState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primary, AppTheme.secondary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Icon(Icons.verified_user_outlined,
                color: Colors.white, size: 32),
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Verify your number',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Enter the 6-digit code sent to $_fullPhone',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: TextButton(
            onPressed: () => setState(() => _step = _AuthStep.phone),
            child: const Text(
              'Wrong number?',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppTheme.primary,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: List.generate(6, (idx) {
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: idx < 5 ? 6 : 0),
                child: TextField(
                  controller: _otpControllers[idx],
                  focusNode: _otpFocusNodes[idx],
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                  decoration: InputDecoration(
                    counterText: '',
                    filled: true,
                    fillColor: AppTheme.background,
                    contentPadding: const EdgeInsets.symmetric(vertical: 13),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: AppTheme.primary, width: 1.5),
                    ),
                  ),
                  onChanged: (v) => _handleOtpChanged(idx, v),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.secondary.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.secondary.withOpacity(0.2)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'SMS Code (Demo):',
                style: TextStyle(fontSize: 12.5, color: AppTheme.textSecondary),
              ),
              Text(
                _generatedOtp,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 3,
                  color: AppTheme.secondary,
                ),
              ),
            ],
          ),
        ),
        if (_otpError.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            _otpError,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.danger,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () => _verifyOtp(appState),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: const Text(
            'Verify & Proceed',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: _resendSeconds > 0
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Resend code in ${_resendSeconds}s',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppTheme.textMuted,
                    ),
                  ),
                )
              : TextButton(
                  onPressed: () => _issueOtp(appState),
                  child: const Text(
                    'Resend OTP',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildProfileStep(AppState appState) {
    ImageProvider? avatarProvider;
    if (_avatarBytes != null) {
      avatarProvider = MemoryImage(_avatarBytes!);
    } else if (_returningAvatarUrl.isNotEmpty) {
      avatarProvider = NetworkImage(_returningAvatarUrl);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Profile Info',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Please provide your photo and details to finish setting up.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 18),

        // 1. Profile Picture
        Center(
          child: GestureDetector(
            onTap: () => _pickAvatar(appState),
            child: SizedBox(
              width: 96,
              height: 96,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.primary.withOpacity(0.10),
                        border: Border.all(
                          color: AppTheme.primary.withOpacity(0.30),
                          width: 2,
                        ),
                      ),
                      child: avatarProvider != null
                          ? CircleAvatar(backgroundImage: avatarProvider)
                          : const Icon(
                              Icons.person_outline_rounded,
                              size: 42,
                              color: AppTheme.primary,
                            ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: AppTheme.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.camera_alt_outlined,
                        color: Colors.white,
                        size: 15,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Tap to add profile picture',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11.5, color: AppTheme.textMuted),
        ),
        const SizedBox(height: 16),

        // 2. Name
        const Text(
          'Name',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.words,
          onChanged: _onNameChanged,
          decoration: _inputDeco('Arjun Sharma', Icons.person_outline),
        ),
        const SizedBox(height: 12),

        // 3. @user name
        const Text(
          'Username',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: _usernameController,
          onChanged: (v) {
            _usernameEdited = true;
            final cleaned = v.replaceAll('@', '').replaceAll(' ', '_');
            if (cleaned != v) {
              _usernameController.text = cleaned;
              _usernameController.selection =
                  TextSelection.collapsed(offset: cleaned.length);
            }
          },
          decoration: _inputDeco('arjun_sharma', Icons.alternate_email),
        ),
        const SizedBox(height: 12),

        // 4. DOB
        const Text(
          'Date of Birth',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 5),
        InkWell(
          onTap: _pickDob,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: AppTheme.background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_outlined,
                    size: 18, color: AppTheme.textSecondary),
                const SizedBox(width: 12),
                Text(
                  _dob.isEmpty ? 'Select date of birth' : _formatDobDisplay(_dob),
                  style: TextStyle(
                    fontSize: 14.5,
                    color: _dob.isEmpty
                        ? AppTheme.textMuted
                        : AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 5. Gender
        const Text(
          'Gender',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 3.1,
          children: _genderOptions.map((opt) {
            final active = _gender == opt.$1;
            return InkWell(
              onTap: () => setState(() => _gender = opt.$1),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                decoration: BoxDecoration(
                  color: active ? AppTheme.primary : AppTheme.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: active ? AppTheme.primary : const Color(0xFFE5E7EB),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  opt.$2,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: active ? Colors.white : AppTheme.textPrimary,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),

        // 6. Status
        const Text(
          'Status',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: _statusController,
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
            return InkWell(
              onTap: () => setState(() => _statusController.text = preset),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.background,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Text(
                  preset,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            );
          }).toList(),
        ),

        if (_profileError.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            _profileError,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.danger,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        const SizedBox(height: 18),
        ElevatedButton(
          onPressed: _isSavingProfile ? null : () => _submitProfile(appState),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Text(
            _isSavingProfile ? 'Saving Profile...' : 'Continue',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDeco(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, size: 18, color: AppTheme.textSecondary),
      filled: true,
      fillColor: AppTheme.background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }
}
