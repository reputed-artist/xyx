import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';
import '../../../routes/app_routes.dart';

class PartnerSearchWidget extends StatefulWidget {
  final VoidCallback onRequestSent;

  const PartnerSearchWidget({super.key, required this.onRequestSent});

  @override
  State<PartnerSearchWidget> createState() => _PartnerSearchWidgetState();
}

class _PartnerSearchWidgetState extends State<PartnerSearchWidget>
    with SingleTickerProviderStateMixin {
  // TODO: Replace with [Riverpod/Bloc] for production
  final _formKey = GlobalKey<FormState>();
  final _phoneCtrl = TextEditingController();
  bool _isSending = false;
  bool _foundUser = false;

  // Mock found user
  static const _mockFoundUser = {
    'name': 'Sophia Chen',
    'phone': '+1 (555) 381-9204',
    'mutualFriends': 0,
  };

  late AnimationController _foundController;
  late Animation<double> _foundAnimation;

  @override
  void initState() {
    super.initState();
    _foundController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _foundAnimation = CurvedAnimation(
      parent: _foundController,
      curve: Curves.easeOutBack,
    );
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _foundController.dispose();
    super.dispose();
  }

  void _searchUser() {
    // TODO: Replace with [Riverpod/Bloc] for production
    if (_formKey.currentState?.validate() ?? false) {
      setState(() {
        _isSending = true;
        _foundUser = false;
      });
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) {
          setState(() {
            _isSending = false;
            _foundUser = true;
          });
          _foundController.forward(from: 0);
        }
      });
    }
  }

  void _sendRequest() {
    // TODO: Replace with [Riverpod/Bloc] for production
    setState(() => _isSending = true);
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        setState(() {
          _isSending = false;
          _foundUser = false;
        });
        _phoneCtrl.clear();
        widget.onRequestSent();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border(left: BorderSide(color: AppTheme.primary, width: 3)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withAlpha(26),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
        gradient: LinearGradient(
          colors: [AppTheme.primary.withAlpha(10), Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withAlpha(26),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_search_rounded,
                  color: AppTheme.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Find Your Partner',
                    style: GoogleFonts.dmSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.bodyText,
                    ),
                  ),
                  Text(
                    'Enter their phone number to connect',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: AppTheme.mutedText,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Search form
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  style: GoogleFonts.dmSans(
                    fontSize: 15,
                    color: AppTheme.bodyText,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'[\d\s\+\(\)\-]'),
                    ),
                    LengthLimitingTextInputFormatter(16),
                  ],
                  decoration: InputDecoration(
                    labelText: 'Partner\'s Phone Number',
                    hintText: '+1 (555) 381-9204',
                    prefixIcon: const Icon(
                      Icons.phone_rounded,
                      size: 20,
                      color: AppTheme.primary,
                    ),
                    suffixIcon: _phoneCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.clear_rounded,
                              size: 18,
                              color: AppTheme.mutedText,
                            ),
                            onPressed: () {
                              _phoneCtrl.clear();
                              setState(() => _foundUser = false);
                            },
                          )
                        : null,
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: (v) {
                    if (v == null || v.trim().length < 7) {
                      return 'Please enter a valid phone number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: _buildSearchButton(),
                ),
              ],
            ),
          ),

          // Found user result
          if (_foundUser) ...[
            const SizedBox(height: 16),
            ScaleTransition(
              scale: _foundAnimation,
              child: _buildFoundUserCard(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSearchButton() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primary, AppTheme.secondary],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withAlpha(64),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isSending ? null : _searchUser,
          borderRadius: BorderRadius.circular(14),
          splashColor: Colors.white.withAlpha(51),
          child: Center(
            child: _isSending
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.search_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Search Partner',
                        style: GoogleFonts.dmSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildFoundUserCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.success.withAlpha(15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.success.withAlpha(77)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppTheme.primary.withAlpha(38),
            child: Text(
              'S',
              style: GoogleFonts.dmSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.primary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _mockFoundUser['name'] as String,
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.bodyText,
                  ),
                ),
                Text(
                  _mockFoundUser['phone'] as String,
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    color: AppTheme.mutedText,
                  ),
                ),
              ],
            ),
          ),
GestureDetector(
  onTap: () {
    Navigator.pushNamed(
      context,
      AppRoutes.partnerConnectionScreen,
    );
    _sendRequest();
  },
  child: Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: AppTheme.primary,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: AppTheme.primary.withAlpha(77),
          blurRadius: 8,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.favorite_rounded,
          color: Colors.white,
          size: 14,
        ),
        const SizedBox(width: 5),
        Text(
          'Connect',
          style: GoogleFonts.dmSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.white,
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
