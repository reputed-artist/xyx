import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/seed_data.dart';
import '../models/app_models.dart';

class AppState extends ChangeNotifier {
  static const _authKey = 'couple_madness_is_auth_v2';
  static const _pinEnabledKey = 'couple_madness_pin_enabled_v1';
  static const _pinCodeKey = 'couple_madness_pin_code_v1';

  AppRoute _route = AppRoute.home;
  PlansSubTab _plansSubTab = PlansSubTab.scheduled;
  bool _isAuthenticated = true; // Temporary login bypass enabled
  PartnerRole _activeRole = PartnerRole.male;

  bool _pinEnabled = false;
  String _pinCode = '';
  bool _isAppLocked = false;

  UserProfile _user = SeedData.demoUserProfile;
  List<MomentItem> _moments = SeedData.initialMoments();
  int _dailyHeartCount = 0;
  int _totalHeartPulses = 189;
  List<PlanItem> _plans = SeedData.initialPlans();
  List<ChallengeItem> _challenges = SeedData.initialChallenges();
  List<ChallengeSuggestion> _challengeSuggestions =
      SeedData.initialChallengeSuggestions();
  List<LifeGoalItem> _lifeGoals = SeedData.initialLifeGoals();
  List<PlanItem> _suggestions = SeedData.initialSuggestions();
  List<ChatMessage> _messages = SeedData.initialChatMessages();
  List<NotificationItem> _notifications = SeedData.initialNotifications();
  bool _isPartnerConnected = true;
  String _connectedPartnerName = SeedData.partnerName;
  DateTime _connectedSinceDate = SeedData.initialConnectedSinceDate;
  String _connectedSinceLabel = SeedData.connectedSinceLabel;
  List<PendingPartnerRequest> _pendingRequests =
      SeedData.initialPendingRequests();
  List<SuggestedProfileActivity> _profileSuggestions =
      SeedData.initialProfileSuggestions();

  bool _heartNotifs = true;
  bool _activityNotifs = true;
  bool _momentNotifs = true;

  String? _toastMessage;
  Color _toastColor = const Color(0xFFE8445A);

  AppState() {
    _loadPreferences();
  }

  // Getters
  AppRoute get route => _route;
  PlansSubTab get plansSubTab => _plansSubTab;
  bool get isAuthenticated => _isAuthenticated;
  PartnerRole get activeRole => _activeRole;
  bool get pinEnabled => _pinEnabled;
  bool get isAppLocked => _isAppLocked;
  UserProfile get user => _user;
  List<MomentItem> get moments => _moments;
  int get dailyHeartCount => _dailyHeartCount;
  int get totalHeartPulses => _totalHeartPulses;
  List<PlanItem> get plans => _plans;
  List<ChallengeItem> get challenges => _challenges;
  List<ChallengeSuggestion> get challengeSuggestions => _challengeSuggestions;
  List<LifeGoalItem> get lifeGoals => _lifeGoals;
  List<PlanItem> get suggestions => _suggestions;
  List<ChatMessage> get messages => _messages;
  List<NotificationItem> get notifications => _notifications;
  int get unreadNotifCount => _notifications.where((n) => n.unread).length;
  bool get isPartnerConnected => _isPartnerConnected;
  String get connectedPartnerName => _connectedPartnerName;
  DateTime get connectedSinceDate => _connectedSinceDate;
  String get connectedSinceLabel => _connectedSinceLabel;
  List<PendingPartnerRequest> get pendingRequests => _pendingRequests;
  List<SuggestedProfileActivity> get profileSuggestions => _profileSuggestions;
  bool get heartNotifs => _heartNotifs;
  bool get activityNotifs => _activityNotifs;
  bool get momentNotifs => _momentNotifs;
  String? get toastMessage => _toastMessage;
  Color get toastColor => _toastColor;

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final savedAuth = prefs.getBool(_authKey);
    if (savedAuth != null) {
      _isAuthenticated = savedAuth;
      _route = savedAuth ? AppRoute.home : AppRoute.auth;
    }
    final enabled = prefs.getBool(_pinEnabledKey) ?? false;
    final code = prefs.getString(_pinCodeKey) ?? '';
    if (enabled && RegExp(r'^\d{4}$').hasMatch(code)) {
      _pinEnabled = true;
      _pinCode = code;
      _isAppLocked = true;
    }
    notifyListeners();
  }

  void showToast(String text, [Color color = const Color(0xFFE8445A)]) {
    _toastMessage = text;
    _toastColor = color;
    notifyListeners();
  }

  void clearToast() {
    _toastMessage = null;
    notifyListeners();
  }

  void navigate(AppRoute next, {PlansSubTab? plansTab}) {
    if (plansTab != null) {
      _plansSubTab = plansTab;
    }
    _route = next;
    notifyListeners();
  }

  void setPlansSubTab(PlansSubTab tab) {
    _plansSubTab = tab;
    notifyListeners();
  }

  void switchActiveRole(PartnerRole role) {
    _activeRole = role;
    showToast(
      role == PartnerRole.male
          ? 'Switched view to Arjun (Male Partner)'
          : 'Switched view to Priya (Female Partner)',
      const Color(0xFF2980B9),
    );
  }

  // Auth & Temporary Login Bypass
  Future<bool> signIn(String email, String password) async {
    final normalized = email.trim().toLowerCase();
    if ((normalized == 'arjun@couplemadness.app' && password == 'LoveU2025!') ||
        (normalized == _user.email.toLowerCase() && password.length >= 6)) {
      _isAuthenticated = true;
      _route = AppRoute.home;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_authKey, true);
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> signUp({
    required String displayName,
    required String username,
    required String email,
    required String gender,
    required String statusLine,
  }) async {
    _user = _user.copyWith(
      id: 'user-${DateTime.now().millisecondsSinceEpoch}',
      displayName: displayName.trim(),
      username: username.trim().toLowerCase(),
      email: email.trim().toLowerCase(),
      gender: gender,
      statusLine:
          statusLine.trim().isEmpty ? '💕 Living our love story' : statusLine.trim(),
      bio: statusLine.trim().isEmpty
          ? 'Living our love story one moment at a time 💕'
          : statusLine.trim(),
    );
    _activeRole = gender == 'female' ? PartnerRole.female : PartnerRole.male;
    _isAuthenticated = true;
    _route = AppRoute.home;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_authKey, true);
    notifyListeners();
  }

  Future<void> bypassLogin() async {
    _isAuthenticated = true;
    _route = AppRoute.home;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_authKey, true);
    notifyListeners();
  }

  Future<void> signOut() async {
    _isAuthenticated = false;
    _route = AppRoute.auth;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_authKey, false);
    notifyListeners();
  }

  void updateProfile({Uint8List? avatarBytes, Uint8List? coverBytes}) {
    _user = _user.copyWith(
      avatarBytes: avatarBytes,
      coverBytes: coverBytes,
    );
    notifyListeners();
  }

  // 4-Digit App PIN Lock
  Future<void> enablePinLock(String newPin) async {
    if (!RegExp(r'^\d{4}$').hasMatch(newPin)) return;
    _pinEnabled = true;
    _pinCode = newPin;
    _isAppLocked = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_pinEnabledKey, true);
    await prefs.setString(_pinCodeKey, newPin);
    showToast('🔒 4-digit PIN lock enabled!', const Color(0xFF27AE60));
  }

  Future<bool> disablePinLock(String currentPin) async {
    if (currentPin != _pinCode) return false;
    _pinEnabled = false;
    _pinCode = '';
    _isAppLocked = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_pinEnabledKey, false);
    await prefs.remove(_pinCodeKey);
    showToast('PIN lock disabled.', const Color(0xFF1A1A2E));
    return true;
  }

  Future<bool> changePinLock(String currentPin, String newPin) async {
    if (currentPin != _pinCode || !RegExp(r'^\d{4}$').hasMatch(newPin)) {
      return false;
    }
    _pinEnabled = true;
    _pinCode = newPin;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_pinEnabledKey, true);
    await prefs.setString(_pinCodeKey, newPin);
    showToast('🔒 4-digit PIN updated!', const Color(0xFF27AE60));
    return true;
  }

  bool unlockWithPin(String enteredPin) {
    if (!_pinEnabled || enteredPin == _pinCode) {
      _isAppLocked = false;
      notifyListeners();
      return true;
    }
    return false;
  }

  void lockAppNow() {
    if (_pinEnabled && RegExp(r'^\d{4}$').hasMatch(_pinCode)) {
      _isAppLocked = true;
      notifyListeners();
    }
  }

  // Notifications
  void _pushNotif(String title, String type, Color color) {
    _notifications = [
      NotificationItem(
        id: 'n-${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        subtitle: 'Just now',
        type: type,
        color: color,
        unread: true,
      ),
      ..._notifications,
    ];
  }

  void markAllNotificationsRead() {
    _notifications =
        _notifications.map((n) => n.copyWith(unread: false)).toList();
    notifyListeners();
  }

  void markNotificationRead(String id) {
    _notifications = _notifications
        .map((n) => n.id == id ? n.copyWith(unread: false) : n)
        .toList();
    notifyListeners();
  }

  // Hearts
  int sendDailyHeart() {
    _dailyHeartCount++;
    _totalHeartPulses++;
    notifyListeners();
    return _dailyHeartCount;
  }

  // Moments & Activity Proofs
  String addMoment({
    required String text,
    String? imageUrl,
    Uint8List? imageBytes,
    String? videoName,
    LinkedActivityType? linkedType,
    String? linkedId,
    String? linkedTitle,
    ProofStatus? proofStatus,
    PartnerRole? proofSubmittedBy,
    String? proofTimestamp,
    String? proofLocation,
  }) {
    final id = 'm-${DateTime.now().millisecondsSinceEpoch}';
    final isFemale = _activeRole == PartnerRole.female;
    final item = MomentItem(
      id: id,
      userId: isFemale ? SeedData.partnerId : _user.id,
      authorName: isFemale ? SeedData.partnerName : 'You',
      authorAvatarUrl: isFemale ? SeedData.partnerAvatarUrl : _user.avatarUrl,
      text: text,
      imageUrl: imageUrl,
      imageBytes: imageBytes,
      videoName: videoName,
      heartCount: 0,
      createdAt: DateTime.now(),
      isLiked: false,
      linkedType: linkedType,
      linkedId: linkedId,
      linkedTitle: linkedTitle,
      proofStatus: proofStatus,
      proofSubmittedBy: proofSubmittedBy,
      proofTimestamp: proofTimestamp,
      proofLocation: proofLocation,
    );
    _moments = [item, ..._moments];

    if (linkedType != null && linkedId != null) {
      if (linkedType == LinkedActivityType.plan) {
        _plans = _plans
            .map((p) => p.id == linkedId
                ? p.copyWith(
                    status: BadgeStatus.pending,
                    statusLabel: 'Proof Sent',
                    proofStatus: ProofStatus.pendingVerification,
                    proofMomentId: id,
                  )
                : p)
            .toList();
      } else if (linkedType == LinkedActivityType.challenge) {
        _challenges = _challenges
            .map((c) => c.id == linkedId
                ? c.copyWith(
                    status: ChallengeStatus.proofSubmitted,
                    proofStatus: ProofStatus.pendingVerification,
                    proofMomentId: id,
                  )
                : c)
            .toList();
      } else if (linkedType == LinkedActivityType.goal) {
        _lifeGoals = _lifeGoals
            .map((g) => g.id == linkedId
                ? g.copyWith(
                    status: LifeGoalStatus.proofSubmitted,
                    proofStatus: ProofStatus.pendingVerification,
                    proofMomentId: id,
                  )
                : g)
            .toList();
      }
      _pushNotif(
        '${isFemale ? "Priya" : "Arjun"} submitted proof for "${linkedTitle ?? "Activity"}"',
        'moment',
        const Color(0xFF9B59B6),
      );
      showToast(
        'Proof added to Moments! Partner can now verify it. 📸',
        const Color(0xFF27AE60),
      );
    } else {
      showToast('Moment shared with your partner! 💕', const Color(0xFF27AE60));
    }
    return id;
  }

  void submitActivityProof({
    required LinkedActivityType linkedType,
    required String linkedId,
    required String text,
    Uint8List? imageBytes,
    String? locationTag,
  }) {
    String linkedTitle = 'Activity';
    if (linkedType == LinkedActivityType.plan) {
      linkedTitle =
          _plans.firstWhere((p) => p.id == linkedId, orElse: () => _plans.first).title;
    } else if (linkedType == LinkedActivityType.challenge) {
      linkedTitle = _challenges
          .firstWhere((c) => c.id == linkedId, orElse: () => _challenges.first)
          .title;
    } else {
      linkedTitle = _lifeGoals
          .firstWhere((g) => g.id == linkedId, orElse: () => _lifeGoals.first)
          .title;
    }

    final now = TimeOfDay.now();
    final stamp =
        'Today, ${now.hourOfPeriod == 0 ? 12 : now.hourOfPeriod}:${now.minute.toString().padLeft(2, '0')} ${now.period == DayPeriod.am ? 'AM' : 'PM'}';

    addMoment(
      text: text,
      imageBytes: imageBytes,
      linkedType: linkedType,
      linkedId: linkedId,
      linkedTitle: linkedTitle,
      proofStatus: ProofStatus.pendingVerification,
      proofSubmittedBy: _activeRole,
      proofTimestamp: stamp,
      proofLocation:
          (locationTag == null || locationTag.trim().isEmpty)
              ? 'Checked in together'
              : locationTag.trim(),
    );
  }

  void verifyProofMoment(String momentId, bool approved, [String? reason]) {
    final idx = _moments.indexWhere((m) => m.id == momentId);
    if (idx == -1) return;
    final target = _moments[idx];

    _moments = _moments
        .map((m) => m.id == momentId
            ? m.copyWith(
                proofStatus:
                    approved ? ProofStatus.verified : ProofStatus.rejected,
                proofRejectionReason: approved
                    ? null
                    : ((reason?.trim().isNotEmpty ?? false)
                        ? reason!.trim()
                        : 'Needs clearer proof'),
                clearRejectionReason: approved,
              )
            : m)
        .toList();

    if (target.linkedType == LinkedActivityType.plan &&
        target.linkedId != null) {
      _plans = _plans
          .map((p) => p.id == target.linkedId
              ? p.copyWith(
                  status: approved ? BadgeStatus.completed : BadgeStatus.warning,
                  statusLabel: approved ? 'Verified' : 'Proof Rejected',
                  proofStatus:
                      approved ? ProofStatus.verified : ProofStatus.rejected,
                  reasonNote: approved ? p.reasonNote : reason?.trim(),
                )
              : p)
          .toList();
    } else if (target.linkedType == LinkedActivityType.challenge &&
        target.linkedId != null) {
      _challenges = _challenges
          .map((c) => c.id == target.linkedId
              ? c.copyWith(
                  status: approved
                      ? ChallengeStatus.completed
                      : ChallengeStatus.accepted,
                  proofStatus:
                      approved ? ProofStatus.verified : ProofStatus.rejected,
                  rejectionReason: approved ? null : reason?.trim(),
                  clearRejectionReason: approved,
                )
              : c)
          .toList();
    } else if (target.linkedType == LinkedActivityType.goal &&
        target.linkedId != null) {
      _lifeGoals = _lifeGoals
          .map((g) => g.id == target.linkedId
              ? g.copyWith(
                  status: approved
                      ? LifeGoalStatus.achieved
                      : LifeGoalStatus.active,
                  proofStatus:
                      approved ? ProofStatus.verified : ProofStatus.rejected,
                )
              : g)
          .toList();
    }

    if (approved) {
      _pushNotif(
        'Proof verified for "${target.linkedTitle ?? 'activity'}" ✅',
        'activity',
        const Color(0xFF27AE60),
      );
      showToast(
        '✅ Proof accepted & activity marked verified!',
        const Color(0xFF27AE60),
      );
    } else {
      _pushNotif(
        'Proof requested again for "${target.linkedTitle ?? 'activity'}"',
        'activity',
        const Color(0xFFE74C3C),
      );
      showToast(
        'Proof declined with feedback — partner can re-upload.',
        const Color(0xFFF39C12),
      );
    }
  }

  void toggleMomentLike(String momentId) {
    _moments = _moments
        .map((m) => m.id == momentId
            ? m.copyWith(
                isLiked: !m.isLiked,
                heartCount:
                    m.isLiked ? max(0, m.heartCount - 1) : m.heartCount + 1,
              )
            : m)
        .toList();
    notifyListeners();
  }

  // Plans & Schedule Requests
  void addPlan(PlanItem plan) {
    _plans = [plan, ..._plans];
    showToast('✨ "${plan.title}" added to your schedule.');
  }

  void requestPlanSchedule({
    required String title,
    required String time,
    required String description,
    String? details,
    String? iconName,
    Color? color,
  }) {
    final targetPartner =
        _activeRole == PartnerRole.male ? PartnerRole.female : PartnerRole.male;
    final senderLabel = _activeRole == PartnerRole.male ? 'Arjun' : 'Priya';
    final receiverLabel = targetPartner == PartnerRole.male ? 'Arjun' : 'Priya';

    final newReq = PlanItem(
      id: 'plan-req-${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      time: time,
      description: description.trim().isEmpty
          ? 'Requested by $senderLabel for $receiverLabel.'
          : description.trim(),
      details: (details != null && details.trim().isNotEmpty)
          ? details.trim()
          : 'Plan schedule request sent from $senderLabel to $receiverLabel.',
      iconName: iconName ?? 'event',
      color: color ??
          (_activeRole == PartnerRole.male
              ? const Color(0xFF9B59B6)
              : const Color(0xFFE8445A)),
      status: BadgeStatus.pending,
      statusLabel: 'Requested',
      isRequest: true,
      requestStatus: PlanRequestStatus.pending,
      requestedBy: _activeRole,
      requestedTo: targetPartner,
    );
    _plans = [newReq, ..._plans];
    _pushNotif(
      '$senderLabel requested a plan: "$title"',
      'activity',
      const Color(0xFFE8445A),
    );
    showToast('💌 Plan request sent to $receiverLabel!', const Color(0xFF27AE60));
  }

  void respondToPlanRequest(String planId, bool accept, [String? reason]) {
    final idx = _plans.indexWhere((p) => p.id == planId);
    final target = idx != -1 ? _plans[idx] : null;
    _plans = _plans.map((p) {
      if (p.id != planId) return p;
      if (accept) {
        return p.copyWith(
          isRequest: false,
          requestStatus: PlanRequestStatus.accepted,
          status: BadgeStatus.active,
          statusLabel: 'Upcoming',
        );
      }
      return p.copyWith(
        requestStatus: PlanRequestStatus.rejected,
        status: BadgeStatus.warning,
        statusLabel: 'Declined',
        rejectionReason: (reason?.trim().isNotEmpty ?? false)
            ? reason!.trim()
            : 'Cannot make this time',
      );
    }).toList();

    if (target != null) {
      if (accept) {
        _pushNotif('Plan "${target.title}" accepted! 🎉', 'activity',
            const Color(0xFF27AE60));
        showToast(
          '✅ "${target.title}" accepted & added to schedule!',
          const Color(0xFF27AE60),
        );
      } else {
        _pushNotif(
          'Plan "${target.title}" declined: ${(reason?.trim().isNotEmpty ?? false) ? reason!.trim() : "Schedule conflict"}',
          'activity',
          const Color(0xFFE74C3C),
        );
        showToast('Plan declined with reason.', const Color(0xFF1A1A2E));
      }
    }
  }

  void markPlanDone(String planId) {
    _plans = _plans
        .map((p) => p.id == planId
            ? p.copyWith(status: BadgeStatus.completed, statusLabel: 'Completed')
            : p)
        .toList();
    showToast('✅ Plan marked as done!', const Color(0xFF27AE60));
  }

  void reschedulePlan(String planId, String newTime) {
    _plans = _plans
        .map((p) => p.id == planId ? p.copyWith(time: newTime) : p)
        .toList();
    showToast('🔄 Plan rescheduled to $newTime');
  }

  void givePlanReason(String planId, String reason) {
    _plans = _plans
        .map((p) => p.id == planId ? p.copyWith(reasonNote: reason) : p)
        .toList();
    showToast('💬 Reason sent: "$reason"');
  }

  void shuffleSuggestions() {
    _suggestions = [..._suggestions]..shuffle();
    showToast('Suggestions refreshed. Flip any card to swap in another idea.');
  }

  void flipSuggestion(String suggestionId) {
    final idx = _suggestions.indexWhere((s) => s.id == suggestionId);
    if (idx == -1 || _suggestions.length <= 4) return;
    final next = [..._suggestions];
    final replaced = next[idx];
    final replacement = next[4];
    next[idx] = replacement;
    next.removeAt(4);
    next.add(replaced);
    _suggestions = next;
    notifyListeners();
  }

  // Challenges + Refreshable Suggestions
  void shuffleChallengeSuggestions() {
    _challengeSuggestions = [..._challengeSuggestions]..shuffle();
    showToast('Challenge ideas refreshed! Flip any card for another challenge.');
  }

  void flipChallengeSuggestion(String challengeSuggestionId) {
    final idx =
        _challengeSuggestions.indexWhere((c) => c.id == challengeSuggestionId);
    if (idx == -1 || _challengeSuggestions.length <= 4) return;
    final next = [..._challengeSuggestions];
    final replaced = next[idx];
    final replacement = next[4];
    next[idx] = replacement;
    next.removeAt(4);
    next.add(replaced);
    _challengeSuggestions = next;
    notifyListeners();
  }

  void createChallenge({
    required String title,
    required String description,
    required String scheduledTime,
    required String rewardOrStake,
  }) {
    final targetPartner =
        _activeRole == PartnerRole.male ? PartnerRole.female : PartnerRole.male;
    final senderLabel = _activeRole == PartnerRole.male ? 'Arjun' : 'Priya';
    final receiverLabel = targetPartner == PartnerRole.male ? 'Arjun' : 'Priya';

    final newChallenge = ChallengeItem(
      id: 'ch-${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      description: description,
      scheduledTime: scheduledTime,
      rewardOrStake: rewardOrStake.trim().isEmpty
          ? 'Winner picks next date spot'
          : rewardOrStake.trim(),
      createdBy: _activeRole,
      targetPartner: targetPartner,
      status: ChallengeStatus.pending,
      proofStatus: ProofStatus.none,
      color: _activeRole == PartnerRole.male
          ? const Color(0xFF9B59B6)
          : const Color(0xFFE8445A),
    );
    _challenges = [newChallenge, ..._challenges];
    _pushNotif(
      '$senderLabel challenged $receiverLabel: "$title"',
      'activity',
      const Color(0xFF9B59B6),
    );
    showToast('🔥 Challenge sent to $receiverLabel!', const Color(0xFF27AE60));
  }

  void respondToChallenge(String challengeId, bool accept, [String? reason]) {
    final idx = _challenges.indexWhere((c) => c.id == challengeId);
    final ch = idx != -1 ? _challenges[idx] : null;
    _challenges = _challenges.map((c) {
      if (c.id != challengeId) return c;
      if (accept) {
        return c.copyWith(
          status: ChallengeStatus.accepted,
          clearRejectionReason: true,
        );
      }
      return c.copyWith(
        status: ChallengeStatus.rejected,
        rejectionReason: (reason?.trim().isNotEmpty ?? false)
            ? reason!.trim()
            : 'Not up for this one right now',
      );
    }).toList();

    if (ch != null) {
      showToast(
        accept
            ? '🔥 Challenge "${ch.title}" accepted & added to Scheduled!'
            : 'Challenge declined with reason.',
        accept ? const Color(0xFF27AE60) : const Color(0xFF1A1A2E),
      );
    }
  }

  // Life Goals (Open / Surprise)
  void createLifeGoal({
    required String title,
    required String category,
    required String targetDate,
    required String description,
    required GoalVisibility visibility,
  }) {
    const colorMap = <String, Color>{
      'Travel': Color(0xFFE8445A),
      'Milestone': Color(0xFF9B59B6),
      'Adventure': Color(0xFFF39C12),
      'Finance': Color(0xFF27AE60),
      'Habit': Color(0xFF2980B9),
    };
    final newGoal = LifeGoalItem(
      id: 'goal-${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      category: category,
      targetDate: targetDate.trim().isEmpty ? 'This Year' : targetDate.trim(),
      description:
          description.trim().isEmpty ? 'Shared couple milestone.' : description.trim(),
      createdBy: _activeRole,
      visibility: visibility,
      status: LifeGoalStatus.active,
      proofStatus: ProofStatus.none,
      color: colorMap[category] ?? const Color(0xFF27AE60),
    );
    _lifeGoals = [newGoal, ..._lifeGoals];
    showToast(
      visibility == GoalVisibility.surprise
          ? '🎁 Surprise life goal saved (hidden from partner)!'
          : '🌟 Open life goal "$title" added!',
      const Color(0xFF27AE60),
    );
  }

  void toggleLifeGoalVisibility(String goalId) {
    final idx = _lifeGoals.indexWhere((g) => g.id == goalId);
    if (idx == -1) return;
    final target = _lifeGoals[idx];
    final nextVis = target.visibility == GoalVisibility.surprise
        ? GoalVisibility.open
        : GoalVisibility.surprise;
    _lifeGoals = _lifeGoals
        .map((g) => g.id == goalId ? g.copyWith(visibility: nextVis) : g)
        .toList();
    showToast(
      nextVis == GoalVisibility.open
          ? '🌍 "${target.title}" is now Open to both partners!'
          : '🎁 "${target.title}" is now kept as a Surprise!',
      const Color(0xFF2980B9),
    );
  }

  // Chat
  void sendMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final now = TimeOfDay.now();
    final formatted =
        '${now.hourOfPeriod == 0 ? 12 : now.hourOfPeriod}:${now.minute.toString().padLeft(2, '0')} ${now.period == DayPeriod.am ? 'AM' : 'PM'}';
    _messages = [
      ..._messages,
      ChatMessage(
        id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
        isFromYou: true,
        text: trimmed,
        timestamp: formatted,
      ),
    ];
    notifyListeners();
  }

  // Partner Connection
  void disconnectPartner() {
    _isPartnerConnected = false;
    showToast('Partner disconnected.', const Color(0xFF1A1A2E));
  }

  void connectPartner([String? name]) {
    if (!_isPartnerConnected) {
      _connectedSinceDate = DateTime.now();
      _connectedSinceLabel = 'Today';
    }
    _isPartnerConnected = true;
    if (name != null && name.isNotEmpty) {
      _connectedPartnerName = name;
    }
    showToast(
      '🎉 Partner connected! Your timeline is now shared.',
      const Color(0xFF27AE60),
    );
  }

  void acceptPendingRequest(String id) {
    final req = _pendingRequests.firstWhere(
      (r) => r.id == id,
      orElse: () => _pendingRequests.first,
    );
    _pendingRequests = _pendingRequests.where((r) => r.id != id).toList();
    if (!_isPartnerConnected) {
      _connectedSinceDate = DateTime.now();
      _connectedSinceLabel = 'Today';
    }
    _isPartnerConnected = true;
    _connectedPartnerName = req.name;
    showToast("You're now connected with ${req.name}! 🎉", const Color(0xFF27AE60));
  }

  void declinePendingRequest(String id) {
    _pendingRequests = _pendingRequests.where((r) => r.id != id).toList();
    showToast('Request declined', const Color(0xFF1A1A2E));
  }

  void addPendingRequest(PendingPartnerRequest req) {
    _pendingRequests = [req, ..._pendingRequests];
    showToast('Connection request sent! 💌', const Color(0xFF27AE60));
  }

  // Profile Suggestions & Settings
  void toggleProfileSuggestion(String id) {
    final idx = _profileSuggestions.indexWhere((a) => a.id == id);
    if (idx == -1) return;
    final target = _profileSuggestions[idx];
    final nextAdded = !target.isAdded;
    _profileSuggestions = _profileSuggestions
        .map((a) => a.id == id ? a.copyWith(isAdded: nextAdded) : a)
        .toList();
    if (nextAdded) {
      _plans = [
        PlanItem(
          id: 'plan-${DateTime.now().millisecondsSinceEpoch}',
          title: target.title,
          time: 'Planned',
          description: target.description,
          details: 'Estimated duration: ${target.duration}',
          iconName: 'event',
          color: target.color,
          status: BadgeStatus.pending,
          statusLabel: 'Planned',
        ),
        ..._plans,
      ];
      showToast('📅 "${target.title}" added to your plans!', const Color(0xFF27AE60));
    } else {
      showToast('Activity removed from plans', const Color(0xFF1A1A2E));
    }
  }

  void shuffleProfileSuggestions() {
    _profileSuggestions = [..._profileSuggestions]..shuffle();
    showToast('Refreshed suggestions for you ✨');
  }

  void updateSettings({
    bool? heartNotifs,
    bool? activityNotifs,
    bool? momentNotifs,
  }) {
    if (heartNotifs != null) _heartNotifs = heartNotifs;
    if (activityNotifs != null) _activityNotifs = activityNotifs;
    if (momentNotifs != null) _momentNotifs = momentNotifs;
    notifyListeners();
  }

  // Couple Level & Compatibility Game Stats (Profile Only)
  CoupleGameStats get coupleGameStats {
    final completedPlansCount = _plans
        .where((p) =>
            !p.isRequest &&
            (p.status == BadgeStatus.completed ||
                p.proofStatus == ProofStatus.verified))
        .length;
    final completedChallengesCount = _challenges
        .where((c) =>
            c.status == ChallengeStatus.completed ||
            c.proofStatus == ProofStatus.verified)
        .length;
    final activitiesCompleted = completedPlansCount + completedChallengesCount;

    final verifiedProofsCount =
        _moments.where((m) => m.proofStatus == ProofStatus.verified).length;
    final plansImplemented = _plans.where((p) => !p.isRequest).length;
    final goalsAchieved = _lifeGoals
        .where((g) =>
            g.status == LifeGoalStatus.achieved ||
            g.proofStatus == ProofStatus.verified)
        .length;

    final malePlanAccepted = _plans
        .where((p) =>
            p.requestStatus == PlanRequestStatus.accepted &&
            p.requestedTo == PartnerRole.male)
        .length;
    final femalePlanAccepted = _plans
        .where((p) =>
            p.requestStatus == PlanRequestStatus.accepted &&
            p.requestedTo == PartnerRole.female)
        .length;

    bool isChAccepted(ChallengeStatus s) =>
        s == ChallengeStatus.accepted ||
        s == ChallengeStatus.proofSubmitted ||
        s == ChallengeStatus.completed;

    final maleChAccepted = _challenges
        .where((c) => isChAccepted(c.status) && c.targetPartner == PartnerRole.male)
        .length;
    final femaleChAccepted = _challenges
        .where((c) => isChAccepted(c.status) && c.targetPartner == PartnerRole.female)
        .length;

    final maleAcceptedCount = malePlanAccepted + maleChAccepted;
    final femaleAcceptedCount = femalePlanAccepted + femaleChAccepted;

    final rejectedPlans = _plans
        .where((p) => p.requestStatus == PlanRequestStatus.rejected)
        .length;
    final rejectedChallenges =
        _challenges.where((c) => c.status == ChallengeStatus.rejected).length;
    final totalAccepted = maleAcceptedCount + femaleAcceptedCount;
    final totalRejected = rejectedPlans + rejectedChallenges;

    final xp = activitiesCompleted * 75 +
        verifiedProofsCount * 40 +
        goalsAchieved * 110 +
        _lifeGoals.length * 25 +
        plansImplemented * 35 +
        totalAccepted * 45 +
        min(120, _totalHeartPulses ~/ 3);

    const tiers = [
      (level: 1, min: 0, max: 200, title: 'Spark Duo'),
      (level: 2, min: 200, max: 450, title: 'Synced Hearts'),
      (level: 3, min: 450, max: 750, title: 'Adventure Partners'),
      (level: 4, min: 750, max: 1100, title: 'Power Couple'),
      (level: 5, min: 1100, max: 1500, title: 'Dream Architects'),
    ];

    int level = 6;
    String rankTitle = 'Eternal Legends';
    int floorXp = 1500;
    int nextXp = 1950;

    final matched = tiers.where((t) => xp < t.max).toList();
    if (matched.isNotEmpty) {
      final t = matched.first;
      level = t.level;
      rankTitle = t.title;
      floorXp = t.min;
      nextXp = t.max;
    } else {
      final extra = (xp - 1500) ~/ 450;
      level = 6 + extra;
      floorXp = 1500 + extra * 450;
      nextXp = floorXp + 450;
    }

    final progress = (((xp - floorXp) / max(1, nextXp - floorXp)) * 100)
        .round()
        .clamp(4, 100);

    final acceptanceRate = totalAccepted + totalRejected > 0
        ? totalAccepted / (totalAccepted + totalRejected)
        : 0.85;
    final balanceRatio = totalAccepted > 0
        ? 1 -
            (maleAcceptedCount - femaleAcceptedCount).abs() /
                max(1, totalAccepted + 1)
        : 0.8;
    final proofMomentCount = _moments.where((m) => m.proofStatus != null).length;
    final proofTrust =
        proofMomentCount > 0 ? verifiedProofsCount / proofMomentCount : 0.85;
    final goalMomentum = min(1.0, (goalsAchieved + activitiesCompleted) / 5);

    final rawCompat = (52 +
            acceptanceRate * 18 +
            balanceRatio * 12 +
            proofTrust * 10 +
            goalMomentum * 8)
        .round();
    final compatibilityPercent =
        _isPartnerConnected ? rawCompat.clamp(55, 100) : 0;

    final compatTier = compatibilityPercent >= 92
        ? 'Unbreakable Bond'
        : compatibilityPercent >= 82
            ? 'Deep Harmony'
            : compatibilityPercent >= 70
                ? 'Strong Sync'
                : 'Growing Together';

    return CoupleGameStats(
      level: level,
      rankTitle: rankTitle,
      xp: xp,
      currentLevelFloorXp: floorXp,
      nextLevelXp: nextXp,
      levelProgressPercent: progress,
      activitiesCompleted: activitiesCompleted,
      verifiedProofsCount: verifiedProofsCount,
      goalsAchieved: goalsAchieved,
      totalGoals: _lifeGoals.length,
      plansImplemented: plansImplemented,
      maleAcceptedCount: maleAcceptedCount,
      femaleAcceptedCount: femaleAcceptedCount,
      compatibilityPercent: compatibilityPercent,
      compatibilityTier: compatTier,
    );
  }
}
