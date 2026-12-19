import React, { createContext, useContext, useEffect, useMemo, useRef, useState } from 'react';
import {
  AppRoute,
  ChallengeItem,
  ChallengeSuggestion,
  ChatAttachment,
  ChatMessage,
  LifeGoalItem,
  Moment,
  MomentComment,
  NotificationItem,
  PartnerRole,
  PendingPartnerRequest,
  PlanItem,
  SuggestedProfileActivity,
  UserProfile,
} from '../types';
import {
  DEMO_USER_PROFILE,
  INITIAL_CHALLENGES,
  INITIAL_CHALLENGE_SUGGESTIONS,
  INITIAL_CHAT_MESSAGES,
  INITIAL_LIFE_GOALS,
  INITIAL_MOMENTS,
  INITIAL_NOTIFICATIONS,
  INITIAL_PENDING_REQUESTS,
  INITIAL_PLANS,
  INITIAL_PROFILE_SUGGESTIONS,
  INITIAL_SUGGESTIONS,
  PARTNER_INFO,
} from '../data/mockData';

export type PlansSubTab =
  | 'scheduled'
  | 'requests'
  | 'challenges'
  | 'goals'
  | 'suggestions';

export interface CoupleGameStats {
  level: number;
  rankTitle: string;
  xp: number;
  currentLevelFloorXp: number;
  nextLevelXp: number;
  levelProgressPercent: number;
  activitiesCompleted: number;
  verifiedProofsCount: number;
  goalsAchieved: number;
  totalGoals: number;
  plansImplemented: number;
  maleAcceptedCount: number;
  femaleAcceptedCount: number;
  compatibilityPercent: number;
  compatibilityTier: string;
}

interface ToastMessage {
  id: number;
  text: string;
  tone?: 'primary' | 'success' | 'warning' | 'error' | 'muted' | 'info';
}

interface AppContextValue {
  route: AppRoute;
  plansSubTab: PlansSubTab;
  setPlansSubTab: (tab: PlansSubTab) => void;
  navigate: (next: AppRoute, options?: { plansTab?: PlansSubTab }) => void;

  // Auth & Phone OTP registration
  isAuthenticated: boolean;
  user: UserProfile;
  activeRole: PartnerRole;
  signIn: (email: string, password: string) => Promise<{ ok: boolean; error?: string }>;
  signUp: (data: {
    displayName: string;
    username: string;
    email: string;
    gender: UserProfile['gender'];
    statusLine: string;
  }) => Promise<void>;
  completePhoneAuth: (data: {
    phone: string;
    displayName: string;
    username: string;
    dob: string;
    gender: UserProfile['gender'];
    statusLine: string;
    avatarUrl?: string;
  }) => Promise<void>;
  bypassLogin: () => void;
  signOut: () => void;
  updateProfile: (patch: Partial<UserProfile>) => void;

  // Moments + activity proofs
  moments: Moment[];
  addMoment: (
    moment: Omit<
      Moment,
      | 'id'
      | 'userId'
      | 'authorName'
      | 'authorAvatarUrl'
      | 'heartCount'
      | 'createdAt'
      | 'isLiked'
    >
  ) => string;
  updateMoment: (
    momentId: string,
    patch: {
      text: string;
      imageUrl?: string;
      imageUrls?: string[];
      videoUrl?: string;
      videoName?: string;
      linkedType?: 'plan' | 'challenge' | 'goal';
      linkedId?: string;
      linkedTitle?: string;
      proofStatus?: Moment['proofStatus'];
      proofSubmittedBy?: PartnerRole;
      proofTimestamp?: string;
      proofLocation?: string;
    }
  ) => void;
  deleteMoment: (momentId: string) => void;
  toggleMomentLike: (momentId: string) => void;
  addMomentComment: (momentId: string, text: string, parentCommentId?: string) => void;
  toggleMomentCommentLike: (
    momentId: string,
    commentId: string,
    replyId?: string
  ) => void;
  submitActivityProof: (input: {
    linkedType: 'plan' | 'challenge' | 'goal';
    linkedId: string;
    text: string;
    imageUrl?: string;
    imageUrls?: string[];
    videoUrl?: string;
    videoName?: string;
    locationTag?: string;
  }) => void;
  verifyProofMoment: (momentId: string, approved: boolean, reason?: string) => void;

  // Hearts
  dailyHeartCount: number;
  totalHeartPulses: number;
  sendDailyHeart: () => number;

  // Plans & Plan Schedule Requests
  plans: PlanItem[];
  suggestions: PlanItem[];
  addPlan: (plan: Omit<PlanItem, 'id'>) => void;
  requestPlanSchedule: (input: {
    title: string;
    time: string;
    description: string;
    details?: string;
    iconName?: PlanItem['iconName'];
    color?: string;
  }) => void;
  respondToPlanRequest: (planId: string, accept: boolean, reason?: string) => void;
  markPlanDone: (planId: string) => void;
  reschedulePlan: (planId: string, newTime: string) => void;
  givePlanReason: (planId: string, reason: string) => void;
  shuffleSuggestions: () => void;
  flipSuggestion: (suggestionId: string) => void;

  // Challenges
  challenges: ChallengeItem[];
  challengeSuggestions: ChallengeSuggestion[];
  shuffleChallengeSuggestions: () => void;
  flipChallengeSuggestion: (challengeSuggestionId: string) => void;
  createChallenge: (input: {
    title: string;
    description: string;
    scheduledTime: string;
    rewardOrStake: string;
  }) => void;
  respondToChallenge: (challengeId: string, accept: boolean, reason?: string) => void;

  // Life Goals
  lifeGoals: LifeGoalItem[];
  createLifeGoal: (input: {
    title: string;
    category: LifeGoalItem['category'];
    targetDate: string;
    description: string;
    visibility: 'open' | 'surprise';
  }) => void;
  toggleLifeGoalVisibility: (goalId: string) => void;

  // Couple Game Level & Compatibility
  coupleGameStats: CoupleGameStats;

  // Chat
  messages: ChatMessage[];
  sendMessage: (
    text: string,
    options?: { attachment?: ChatAttachment; sentAt?: string }
  ) => void;

  // Notifications
  notifications: NotificationItem[];
  unreadNotifCount: number;
  markAllNotificationsRead: () => void;
  markNotificationRead: (id: string) => void;

  // Partner Connection
  isPartnerConnected: boolean;
  connectedPartnerName: string;
  connectedSinceMs: number;
  connectedSinceLabel: string;
  disconnectPartner: () => void;
  connectPartner: (name?: string) => void;
  pendingRequests: PendingPartnerRequest[];
  acceptPendingRequest: (id: string) => void;
  declinePendingRequest: (id: string) => void;
  addPendingRequest: (req: PendingPartnerRequest) => void;

  // Profile Suggestions & Settings
  profileSuggestions: SuggestedProfileActivity[];
  toggleProfileSuggestion: (id: string) => void;
  shuffleProfileSuggestions: () => void;
  settings: {
    heartNotifs: boolean;
    activityNotifs: boolean;
    momentNotifs: boolean;
    birthdayNotifs: boolean;
    activityRequestNotifs: boolean;
  };
  updateSettings: (
    patch: Partial<{
      heartNotifs: boolean;
      activityNotifs: boolean;
      momentNotifs: boolean;
      birthdayNotifs: boolean;
      activityRequestNotifs: boolean;
    }>
  ) => void;

  // 4-Digit App PIN Lock
  pinEnabled: boolean;
  isAppLocked: boolean;
  enablePinLock: (newPin: string) => void;
  disablePinLock: (currentPin: string) => boolean;
  changePinLock: (currentPin: string, newPin: string) => boolean;
  unlockWithPin: (enteredPin: string) => boolean;
  lockAppNow: () => void;

  toast: ToastMessage | null;
  showToast: (text: string, tone?: ToastMessage['tone']) => void;
}

const STORAGE_KEY = 'couple_madness_session_v3';
const PIN_STORAGE_KEY = 'couple_madness_pin_v1';

const AppContext = createContext<AppContextValue | null>(null);

export const AppProvider: React.FC<{ children: React.ReactNode }> = ({
  children,
}) => {
  const [isAuthenticated, setIsAuthenticated] = useState<boolean>(() => {
    try {
      const saved = localStorage.getItem(STORAGE_KEY);
      if (saved) {
        const parsed = JSON.parse(saved);
        if (typeof parsed.isAuthenticated === 'boolean') {
          return parsed.isAuthenticated;
        }
      }
    } catch {
      // ignore
    }
    return false;
  });

  const [route, setRoute] = useState<AppRoute>(() => {
    try {
      const saved = localStorage.getItem(STORAGE_KEY);
      if (saved && JSON.parse(saved).isAuthenticated === true) return 'home';
    } catch {
      // ignore
    }
    return 'auth';
  });
  const routeRef = useRef<AppRoute>(route);
  routeRef.current = route;

  useEffect(() => {
    if (!window.history.state || !window.history.state.coupleRoute) {
      window.history.replaceState({ coupleRoute: routeRef.current }, '');
    }
    const handlePopState = (ev: PopStateEvent) => {
      const target = ev.state?.coupleRoute as AppRoute | undefined;
      if (target) {
        setRoute(target);
        window.scrollTo({ top: 0, behavior: 'smooth' });
      } else if (routeRef.current !== 'home' && routeRef.current !== 'auth') {
        setRoute('home');
        window.history.pushState({ coupleRoute: 'home' }, '');
        window.scrollTo({ top: 0, behavior: 'smooth' });
      }
    };
    window.addEventListener('popstate', handlePopState);
    return () => window.removeEventListener('popstate', handlePopState);
  }, []);

  const [plansSubTab, setPlansSubTab] = useState<PlansSubTab>('scheduled');

  const [user, setUser] = useState<UserProfile>(() => {
    try {
      const saved = localStorage.getItem(STORAGE_KEY);
      if (saved) {
        const parsed = JSON.parse(saved);
        if (parsed.user) return parsed.user;
      }
    } catch {
      // ignore
    }
    return DEMO_USER_PROFILE;
  });

  const activeRole: PartnerRole = user.gender === 'female' ? 'female' : 'male';

  const [moments, setMoments] = useState<Moment[]>(INITIAL_MOMENTS);
  const [dailyHeartCount, setDailyHeartCount] = useState<number>(0);
  const [totalHeartPulses, setTotalHeartPulses] = useState<number>(189);
  const [plans, setPlans] = useState<PlanItem[]>(INITIAL_PLANS);
  const [challenges, setChallenges] = useState<ChallengeItem[]>(INITIAL_CHALLENGES);
  const [challengeSuggestions, setChallengeSuggestions] = useState<ChallengeSuggestion[]>(
    INITIAL_CHALLENGE_SUGGESTIONS
  );
  const [lifeGoals, setLifeGoals] = useState<LifeGoalItem[]>(INITIAL_LIFE_GOALS);
  const [suggestions, setSuggestions] = useState<PlanItem[]>(INITIAL_SUGGESTIONS);
  const [messages, setMessages] = useState<ChatMessage[]>(INITIAL_CHAT_MESSAGES);
  const [notifications, setNotifications] = useState<NotificationItem[]>(
    INITIAL_NOTIFICATIONS
  );
  const [isPartnerConnected, setIsPartnerConnected] = useState<boolean>(true);
  const [connectedPartnerName, setConnectedPartnerName] = useState<string>(
    PARTNER_INFO.name
  );
  const [connectedSinceMs, setConnectedSinceMs] = useState<number>(() =>
    new Date(2025, 2, 3, 0, 0, 0).getTime()
  );
  const [connectedSinceLabel, setConnectedSinceLabel] = useState<string>(
    PARTNER_INFO.connectedSince
  );
  const [pendingRequests, setPendingRequests] = useState<PendingPartnerRequest[]>(
    INITIAL_PENDING_REQUESTS
  );
  const [profileSuggestions, setProfileSuggestions] = useState<
    SuggestedProfileActivity[]
  >(INITIAL_PROFILE_SUGGESTIONS);
  const [settings, setSettings] = useState({
    heartNotifs: true,
    activityNotifs: true,
    momentNotifs: true,
    birthdayNotifs: true,
    activityRequestNotifs: true,
  });
  const [toast, setToast] = useState<ToastMessage | null>(null);

  const [pinState, setPinState] = useState<{ enabled: boolean; pin: string }>(() => {
    try {
      const savedPin = localStorage.getItem(PIN_STORAGE_KEY);
      if (savedPin) {
        const parsed = JSON.parse(savedPin);
        if (
          typeof parsed.enabled === 'boolean' &&
          typeof parsed.pin === 'string' &&
          /^\d{4}$/.test(parsed.pin)
        ) {
          return { enabled: parsed.enabled, pin: parsed.pin };
        }
      }
    } catch {
      // ignore
    }
    return { enabled: false, pin: '' };
  });

  const [isAppLocked, setIsAppLocked] = useState<boolean>(() => {
    try {
      const savedPin = localStorage.getItem(PIN_STORAGE_KEY);
      if (savedPin) {
        const parsed = JSON.parse(savedPin);
        return Boolean(parsed.enabled && /^\d{4}$/.test(parsed.pin));
      }
    } catch {
      // ignore
    }
    return false;
  });

  useEffect(() => {
    try {
      localStorage.setItem(PIN_STORAGE_KEY, JSON.stringify(pinState));
    } catch {
      // ignore
    }
  }, [pinState]);

  useEffect(() => {
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify({ isAuthenticated, user }));
    } catch {
      // ignore
    }
  }, [isAuthenticated, user]);

  useEffect(() => {
    if (!toast) return;
    const timer = setTimeout(() => setToast(null), 3000);
    return () => clearTimeout(timer);
  }, [toast]);

  const showToast = (text: string, tone: ToastMessage['tone'] = 'primary') => {
    setToast({ id: Date.now(), text, tone });
  };

  const pushNotif = (
    title: string,
    type: NotificationItem['type'],
    color: string
  ) => {
    setNotifications((prev) => [
      {
        id: `n-${Date.now()}`,
        title,
        subtitle: 'Just now',
        type,
        color,
        unread: true,
      },
      ...prev,
    ]);
  };

  const navigate = (next: AppRoute, options?: { plansTab?: PlansSubTab }) => {
    if (options?.plansTab) {
      setPlansSubTab(options.plansTab);
    }
    if (next !== routeRef.current && next !== 'auth') {
      if (next === 'home') {
        window.history.replaceState({ coupleRoute: 'home' }, '');
      } else {
        window.history.pushState({ coupleRoute: next }, '');
      }
    }
    setRoute(next);
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  const signIn = async (email: string, password: string) => {
    await new Promise((r) => setTimeout(r, 400));
    const normalized = email.trim().toLowerCase();
    if (
      (normalized === 'arjun@couplemadness.app' && password === 'LoveU2025!') ||
      (normalized === user.email.toLowerCase() && password.length >= 6)
    ) {
      setIsAuthenticated(true);
      setRoute('home');
      return { ok: true };
    }
    return {
      ok: false,
      error: 'Invalid credentials — use the demo account below to sign in',
    };
  };

  const signUp = async (data: {
    displayName: string;
    username: string;
    email: string;
    gender: UserProfile['gender'];
    statusLine: string;
  }) => {
    await new Promise((r) => setTimeout(r, 400));
    setUser({
      ...DEMO_USER_PROFILE,
      id: `user-${Date.now()}`,
      email: data.email.trim().toLowerCase(),
      username: data.username.trim().toLowerCase(),
      displayName: data.displayName.trim(),
      gender: data.gender,
      statusLine: data.statusLine.trim() || '💕 Living our love story',
      bio: data.statusLine.trim() || 'Living our love story one moment at a time 💕',
    });
    setIsAuthenticated(true);
    setRoute('home');
  };

  const completePhoneAuth: AppContextValue['completePhoneAuth'] = async (data) => {
    await new Promise((r) => setTimeout(r, 250));
    const cleanUsername = data.username.trim().replace(/^@+/, '').toLowerCase();
    const cleanStatus = data.statusLine.trim() || '💕 Living our love story';
    const nextUser: UserProfile = {
      ...user,
      id: user.id || `user-${Date.now()}`,
      phone: data.phone.trim(),
      displayName: data.displayName.trim(),
      username: cleanUsername,
      dob: data.dob.trim(),
      gender: data.gender,
      statusLine: cleanStatus,
      bio: cleanStatus,
      avatarUrl: data.avatarUrl?.trim() ? data.avatarUrl : user.avatarUrl,
    };
    setUser(nextUser);
    setIsAuthenticated(true);
    setRoute('home');
    showToast(`Welcome, ${nextUser.displayName.split(' ')[0]}! 💕`, 'success');
  };

  const bypassLogin = () => {
    setIsAuthenticated(true);
    setRoute('home');
  };

  const signOut = () => {
    setIsAuthenticated(false);
    setRoute('auth');
  };

  const updateProfile = (patch: Partial<UserProfile>) => {
    setUser((prev) => ({ ...prev, ...patch }));
  };

  const addMoment: AppContextValue['addMoment'] = (input) => {
    const id = `m-${Date.now()}`;
    const isFemale = activeRole === 'female';
    const newMoment: Moment = {
      id,
      userId: isFemale ? PARTNER_INFO.id : user.id,
      authorName: isFemale ? PARTNER_INFO.name : 'You',
      authorAvatarUrl: isFemale ? PARTNER_INFO.avatarUrl : user.avatarUrl,
      text: input.text,
      imageUrl: input.imageUrl ?? input.imageUrls?.[0],
      imageUrls: input.imageUrls,
      videoUrl: input.videoUrl,
      videoName: input.videoName,
      heartCount: 0,
      createdAt: new Date().toISOString(),
      isLiked: false,
      linkedType: input.linkedType,
      linkedId: input.linkedId,
      linkedTitle: input.linkedTitle,
      proofStatus: input.proofStatus,
      proofSubmittedBy: input.proofSubmittedBy,
      proofTimestamp: input.proofTimestamp,
      proofLocation: input.proofLocation,
    };
    setMoments((prev) => [newMoment, ...prev]);

    if (input.linkedType && input.linkedId) {
      if (input.linkedType === 'plan') {
        setPlans((prev) =>
          prev.map((p) =>
            p.id === input.linkedId
              ? {
                  ...p,
                  status: 'pending',
                  statusLabel: 'Proof Sent',
                  proofStatus: 'pending_verification',
                  proofMomentId: id,
                }
              : p
          )
        );
      } else if (input.linkedType === 'challenge') {
        setChallenges((prev) =>
          prev.map((c) =>
            c.id === input.linkedId
              ? {
                  ...c,
                  status: 'proof_submitted',
                  proofStatus: 'pending_verification',
                  proofMomentId: id,
                }
              : c
          )
        );
      } else if (input.linkedType === 'goal') {
        setLifeGoals((prev) =>
          prev.map((g) =>
            g.id === input.linkedId
              ? {
                  ...g,
                  status: 'proof_submitted',
                  proofStatus: 'pending_verification',
                  proofMomentId: id,
                }
              : g
          )
        );
      }
      pushNotif(
        `${isFemale ? 'Priya' : 'Arjun'} submitted proof for "${input.linkedTitle}"`,
        'moment',
        '#9B59B6'
      );
      showToast('Proof added to Moments! Partner can now verify it. 📸', 'success');
    } else {
      showToast('Moment shared with your partner! 💕', 'success');
    }
    return id;
  };

  const updateMoment: AppContextValue['updateMoment'] = (momentId, patch) => {
    const existing = moments.find((m) => m.id === momentId);
    if (!existing) return;

    setMoments((prev) =>
      prev.map((m) =>
        m.id === momentId
          ? {
              ...m,
              text: patch.text,
              imageUrl: patch.imageUrl ?? patch.imageUrls?.[0],
              imageUrls: patch.imageUrls,
              videoUrl: patch.videoUrl,
              videoName: patch.videoName,
              linkedType: patch.linkedType,
              linkedId: patch.linkedId,
              linkedTitle: patch.linkedTitle,
              proofStatus: patch.proofStatus,
              proofSubmittedBy: patch.proofSubmittedBy,
              proofTimestamp: patch.proofTimestamp,
              proofLocation: patch.proofLocation,
            }
          : m
      )
    );

    if (patch.linkedType && patch.linkedId && patch.proofStatus === 'pending_verification') {
      if (patch.linkedType === 'plan') {
        setPlans((prev) =>
          prev.map((p) =>
            p.id === patch.linkedId
              ? {
                  ...p,
                  status: 'pending',
                  statusLabel: 'Proof Sent',
                  proofStatus: 'pending_verification',
                  proofMomentId: momentId,
                }
              : p
          )
        );
      } else if (patch.linkedType === 'challenge') {
        setChallenges((prev) =>
          prev.map((c) =>
            c.id === patch.linkedId
              ? {
                  ...c,
                  status: 'proof_submitted',
                  proofStatus: 'pending_verification',
                  proofMomentId: momentId,
                }
              : c
          )
        );
      } else if (patch.linkedType === 'goal') {
        setLifeGoals((prev) =>
          prev.map((g) =>
            g.id === patch.linkedId
              ? {
                  ...g,
                  status: 'proof_submitted',
                  proofStatus: 'pending_verification',
                  proofMomentId: momentId,
                }
              : g
          )
        );
      }
    }

    showToast('Moment updated! ✨', 'success');
  };

  const deleteMoment = (momentId: string) => {
    const target = moments.find((m) => m.id === momentId);
    if (!target) return;

    setMoments((prev) => prev.filter((m) => m.id !== momentId));

    if (target.linkedType === 'plan' && target.linkedId) {
      setPlans((prev) =>
        prev.map((p) =>
          p.id === target.linkedId &&
          p.proofMomentId === momentId &&
          p.proofStatus !== 'verified'
            ? {
                ...p,
                status: 'active',
                statusLabel: 'Scheduled',
                proofStatus: 'none',
                proofMomentId: undefined,
              }
            : p
        )
      );
    } else if (target.linkedType === 'challenge' && target.linkedId) {
      setChallenges((prev) =>
        prev.map((c) =>
          c.id === target.linkedId &&
          c.proofMomentId === momentId &&
          c.proofStatus !== 'verified'
            ? {
                ...c,
                status: 'accepted',
                proofStatus: 'none',
                proofMomentId: undefined,
              }
            : c
        )
      );
    } else if (target.linkedType === 'goal' && target.linkedId) {
      setLifeGoals((prev) =>
        prev.map((g) =>
          g.id === target.linkedId &&
          g.proofMomentId === momentId &&
          g.proofStatus !== 'verified'
            ? {
                ...g,
                status: 'active',
                proofStatus: 'none',
                proofMomentId: undefined,
              }
            : g
        )
      );
    }

    showToast('Moment deleted from timeline.', 'info');
  };

  const submitActivityProof: AppContextValue['submitActivityProof'] = ({
    linkedType,
    linkedId,
    text,
    imageUrl,
    imageUrls,
    videoUrl,
    videoName,
    locationTag,
  }) => {
    let linkedTitle = 'Activity';
    if (linkedType === 'plan') {
      linkedTitle = plans.find((p) => p.id === linkedId)?.title ?? 'Plan';
    } else if (linkedType === 'challenge') {
      linkedTitle = challenges.find((c) => c.id === linkedId)?.title ?? 'Challenge';
    } else {
      linkedTitle = lifeGoals.find((g) => g.id === linkedId)?.title ?? 'Life Goal';
    }

    const stamp = new Date().toLocaleString([], {
      month: 'short',
      day: 'numeric',
      hour: '2-digit',
      minute: '2-digit',
    });

    addMoment({
      text,
      imageUrl: imageUrl ?? imageUrls?.[0],
      imageUrls,
      videoUrl,
      videoName,
      linkedType,
      linkedId,
      linkedTitle,
      proofStatus: 'pending_verification',
      proofSubmittedBy: activeRole,
      proofTimestamp: stamp,
      proofLocation: locationTag?.trim() || 'Checked in together',
    });
  };

  const verifyProofMoment = (
    momentId: string,
    approved: boolean,
    reason?: string
  ) => {
    const target = moments.find((m) => m.id === momentId);
    if (!target) return;

    setMoments((prev) =>
      prev.map((m) =>
        m.id === momentId
          ? {
              ...m,
              proofStatus: approved ? 'verified' : 'rejected',
              proofRejectionReason: approved ? undefined : reason?.trim() || 'Needs clearer proof',
            }
          : m
      )
    );

    if (target.linkedType === 'plan' && target.linkedId) {
      setPlans((prev) =>
        prev.map((p) =>
          p.id === target.linkedId
            ? {
                ...p,
                status: approved ? 'completed' : 'warning',
                statusLabel: approved ? 'Verified' : 'Proof Rejected',
                proofStatus: approved ? 'verified' : 'rejected',
                reasonNote: approved ? p.reasonNote : reason?.trim(),
              }
            : p
        )
      );
    } else if (target.linkedType === 'challenge' && target.linkedId) {
      setChallenges((prev) =>
        prev.map((c) =>
          c.id === target.linkedId
            ? {
                ...c,
                status: approved ? 'completed' : 'accepted',
                proofStatus: approved ? 'verified' : 'rejected',
                rejectionReason: approved ? undefined : reason?.trim(),
              }
            : c
        )
      );
    } else if (target.linkedType === 'goal' && target.linkedId) {
      setLifeGoals((prev) =>
        prev.map((g) =>
          g.id === target.linkedId
            ? {
                ...g,
                status: approved ? 'achieved' : 'active',
                proofStatus: approved ? 'verified' : 'rejected',
              }
            : g
        )
      );
    }

    if (approved) {
      pushNotif(
        `Proof verified for "${target.linkedTitle ?? 'activity'}" ✅`,
        'activity',
        '#27AE60'
      );
      showToast('✅ Proof accepted & activity marked verified!', 'success');
    } else {
      pushNotif(
        `Proof requested again for "${target.linkedTitle ?? 'activity'}"`,
        'activity',
        '#E74C3C'
      );
      showToast('Proof declined with feedback — partner can re-upload.', 'warning');
    }
  };

  const toggleMomentLike = (momentId: string) => {
    setMoments((prev) =>
      prev.map((m) =>
        m.id === momentId
          ? {
              ...m,
              isLiked: !m.isLiked,
              heartCount: m.isLiked ? Math.max(0, m.heartCount - 1) : m.heartCount + 1,
            }
          : m
      )
    );
  };

  const addMomentComment = (
    momentId: string,
    text: string,
    parentCommentId?: string
  ) => {
    const trimmed = text.trim();
    if (!trimmed) return;
    const isFemale = activeRole === 'female';
    const newComment: MomentComment = {
      id: `mc-${Date.now()}-${Math.random().toString(36).slice(2, 5)}`,
      authorRole: activeRole,
      authorName: isFemale ? connectedPartnerName.split(' ')[0] || 'Priya' : user.displayName.split(' ')[0] || 'Arjun',
      authorAvatarUrl: isFemale ? PARTNER_INFO.avatarUrl : user.avatarUrl,
      text: trimmed,
      createdAt: new Date().toISOString(),
      likeCount: 0,
      likedByRoles: [],
      replies: parentCommentId ? undefined : [],
    };

    setMoments((prev) =>
      prev.map((m) => {
        if (m.id !== momentId) return m;
        const existing = m.comments ?? [];
        if (!parentCommentId) {
          return { ...m, comments: [...existing, newComment] };
        }
        return {
          ...m,
          comments: existing.map((c) =>
            c.id === parentCommentId
              ? { ...c, replies: [...(c.replies ?? []), newComment] }
              : c
          ),
        };
      })
    );
  };

  const toggleMomentCommentLike = (
    momentId: string,
    commentId: string,
    replyId?: string
  ) => {
    const toggleItem = (item: MomentComment): MomentComment => {
      const alreadyLiked = item.likedByRoles.includes(activeRole);
      const nextRoles = alreadyLiked
        ? item.likedByRoles.filter((r) => r !== activeRole)
        : [...item.likedByRoles, activeRole];
      return {
        ...item,
        likedByRoles: nextRoles,
        likeCount: alreadyLiked
          ? Math.max(0, item.likeCount - 1)
          : item.likeCount + 1,
      };
    };

    setMoments((prev) =>
      prev.map((m) => {
        if (m.id !== momentId) return m;
        return {
          ...m,
          comments: (m.comments ?? []).map((c) => {
            if (c.id !== commentId) return c;
            if (!replyId) return toggleItem(c);
            return {
              ...c,
              replies: (c.replies ?? []).map((r) =>
                r.id === replyId ? toggleItem(r) : r
              ),
            };
          }),
        };
      })
    );
  };

  const sendDailyHeart = () => {
    const next = dailyHeartCount + 1;
    setDailyHeartCount(next);
    setTotalHeartPulses((p) => p + 1);
    return next;
  };

  const addPlan = (plan: Omit<PlanItem, 'id'>) => {
    setPlans((prev) => [{ ...plan, id: `plan-${Date.now()}` }, ...prev]);
    showToast(`✨ "${plan.title}" added to your schedule.`, 'primary');
  };

  const requestPlanSchedule: AppContextValue['requestPlanSchedule'] = ({
    title,
    time,
    description,
    details,
    iconName,
    color,
  }) => {
    const targetPartner: PartnerRole = activeRole === 'male' ? 'female' : 'male';
    const senderLabel = activeRole === 'male' ? 'Arjun' : 'Priya';
    const receiverLabel = targetPartner === 'male' ? 'Arjun' : 'Priya';

    const newReq: PlanItem = {
      id: `plan-req-${Date.now()}`,
      title,
      time,
      description:
        description.trim() || `Requested by ${senderLabel} for ${receiverLabel}.`,
      details:
        details?.trim() ||
        `Plan schedule request sent from ${senderLabel} to ${receiverLabel}.`,
      iconName: iconName ?? 'event',
      color: color ?? (activeRole === 'male' ? '#9B59B6' : '#E8445A'),
      status: 'pending',
      statusLabel: 'Requested',
      isRequest: true,
      requestStatus: 'pending',
      requestedBy: activeRole,
      requestedTo: targetPartner,
      proofStatus: 'none',
    };
    setPlans((prev) => [newReq, ...prev]);
    pushNotif(
      `${senderLabel} requested a plan: "${title}"`,
      'activity',
      '#E8445A'
    );
    showToast(`💌 Plan request sent to ${receiverLabel}!`, 'success');
  };

  const respondToPlanRequest = (
    planId: string,
    accept: boolean,
    reason?: string
  ) => {
    const target = plans.find((p) => p.id === planId);
    setPlans((prev) =>
      prev.map((p) => {
        if (p.id !== planId) return p;
        if (accept) {
          return {
            ...p,
            isRequest: false,
            requestStatus: 'accepted',
            status: 'active',
            statusLabel: 'Upcoming',
          };
        }
        return {
          ...p,
          requestStatus: 'rejected',
          status: 'warning',
          statusLabel: 'Declined',
          rejectionReason: reason?.trim() || 'Cannot make this time',
        };
      })
    );
    if (target) {
      if (accept) {
        pushNotif(`Plan "${target.title}" accepted! 🎉`, 'activity', '#27AE60');
        showToast(`✅ "${target.title}" accepted & added to schedule!`, 'success');
      } else {
        pushNotif(
          `Plan "${target.title}" declined: ${reason?.trim() || 'Schedule conflict'}`,
          'activity',
          '#E74C3C'
        );
        showToast(`Plan declined with reason.`, 'muted');
      }
    }
  };

  const markPlanDone = (planId: string) => {
    setPlans((prev) =>
      prev.map((p) =>
        p.id === planId
          ? { ...p, status: 'completed', statusLabel: 'Completed' }
          : p
      )
    );
    const found = plans.find((p) => p.id === planId);
    if (found) showToast(`✅ "${found.title}" marked as done!`, 'success');
  };

  const reschedulePlan = (planId: string, newTime: string) => {
    setPlans((prev) =>
      prev.map((p) => (p.id === planId ? { ...p, time: newTime } : p))
    );
    const found = plans.find((p) => p.id === planId);
    if (found) showToast(`🔄 "${found.title}" rescheduled to ${newTime}`, 'primary');
  };

  const givePlanReason = (planId: string, reason: string) => {
    setPlans((prev) =>
      prev.map((p) => (p.id === planId ? { ...p, reasonNote: reason } : p))
    );
    showToast(`💬 Reason sent: "${reason}"`, 'primary');
  };

  const shuffleSuggestions = () => {
    setSuggestions((prev) => [...prev].sort(() => Math.random() - 0.5));
    showToast('Suggestions refreshed. Flip any card to swap in another idea.', 'primary');
  };

  const flipSuggestion = (suggestionId: string) => {
    setSuggestions((prev) => {
      const idx = prev.findIndex((s) => s.id === suggestionId);
      if (idx === -1 || prev.length <= 4) return prev;
      const next = [...prev];
      const replaced = next[idx];
      const replacement = next[4];
      next[idx] = replacement;
      next.splice(4, 1);
      next.push(replaced);
      return next;
    });
  };

  const createChallenge: AppContextValue['createChallenge'] = ({
    title,
    description,
    scheduledTime,
    rewardOrStake,
  }) => {
    const targetPartner: PartnerRole = activeRole === 'male' ? 'female' : 'male';
    const senderLabel = activeRole === 'male' ? 'Arjun' : 'Priya';
    const receiverLabel = targetPartner === 'male' ? 'Arjun' : 'Priya';

    const newChallenge: ChallengeItem = {
      id: `ch-${Date.now()}`,
      title,
      description,
      scheduledTime,
      rewardOrStake: rewardOrStake.trim() || 'Winner picks next date spot',
      createdBy: activeRole,
      targetPartner,
      status: 'pending',
      proofStatus: 'none',
      color: activeRole === 'male' ? '#9B59B6' : '#E8445A',
    };
    setChallenges((prev) => [newChallenge, ...prev]);
    pushNotif(
      `${senderLabel} challenged ${receiverLabel}: "${title}"`,
      'activity',
      '#9B59B6'
    );
    showToast(`🔥 Challenge sent to ${receiverLabel}!`, 'success');
  };

  const respondToChallenge = (
    challengeId: string,
    accept: boolean,
    reason?: string
  ) => {
    const ch = challenges.find((c) => c.id === challengeId);
    setChallenges((prev) =>
      prev.map((c) => {
        if (c.id !== challengeId) return c;
        if (accept) {
          return { ...c, status: 'accepted', rejectionReason: undefined };
        }
        return {
          ...c,
          status: 'rejected',
          rejectionReason: reason?.trim() || 'Not up for this one right now',
        };
      })
    );
    if (ch) {
      showToast(
        accept
          ? `🔥 Challenge "${ch.title}" accepted & added to Scheduled!`
          : 'Challenge declined with reason.',
        accept ? 'success' : 'muted'
      );
    }
  };

  const shuffleChallengeSuggestions = () => {
    setChallengeSuggestions((prev) => [...prev].sort(() => Math.random() - 0.5));
    showToast('Challenge ideas refreshed! Flip any card for another challenge.', 'primary');
  };

  const flipChallengeSuggestion = (challengeSuggestionId: string) => {
    setChallengeSuggestions((prev) => {
      const idx = prev.findIndex((c) => c.id === challengeSuggestionId);
      if (idx === -1 || prev.length <= 4) return prev;
      const next = [...prev];
      const replaced = next[idx];
      const replacement = next[4];
      next[idx] = replacement;
      next.splice(4, 1);
      next.push(replaced);
      return next;
    });
  };

  const createLifeGoal: AppContextValue['createLifeGoal'] = ({
    title,
    category,
    targetDate,
    description,
    visibility,
  }) => {
    const colorMap: Record<LifeGoalItem['category'], string> = {
      Travel: '#E8445A',
      Milestone: '#9B59B6',
      Adventure: '#F39C12',
      Finance: '#27AE60',
      Habit: '#2980B9',
    };
    const newGoal: LifeGoalItem = {
      id: `goal-${Date.now()}`,
      title,
      category,
      targetDate: targetDate.trim() || 'This Year',
      description: description.trim() || 'Shared couple milestone.',
      createdBy: activeRole,
      visibility,
      status: 'active',
      proofStatus: 'none',
      color: colorMap[category],
    };
    setLifeGoals((prev) => [newGoal, ...prev]);
    showToast(
      visibility === 'surprise'
        ? `🎁 Surprise life goal saved (hidden from partner)!`
        : `🌟 Open life goal "${title}" added!`,
      'success'
    );
  };

  const toggleLifeGoalVisibility = (goalId: string) => {
    const target = lifeGoals.find((g) => g.id === goalId);
    if (!target) return;
    const nextVis = target.visibility === 'surprise' ? 'open' : 'surprise';
    setLifeGoals((prev) =>
      prev.map((g) => (g.id === goalId ? { ...g, visibility: nextVis } : g))
    );
    showToast(
      nextVis === 'open'
        ? `🌍 "${target.title}" is now Open to both partners!`
        : `🎁 "${target.title}" is now kept as a Surprise!`,
      'info'
    );
  };

  const sendMessage = (
    text: string,
    options?: { attachment?: ChatAttachment; sentAt?: string }
  ) => {
    const trimmed = text.trim();
    if (!trimmed && !options?.attachment) return;
    const now = options?.sentAt ? new Date(options.sentAt) : new Date();
    const formatted = now.toLocaleTimeString([], {
      hour: '2-digit',
      minute: '2-digit',
    });
    const msgId = `msg-${Date.now()}-${Math.random().toString(36).slice(2, 6)}`;
    const newMsg: ChatMessage = {
      id: msgId,
      sender: 'you',
      text: trimmed,
      timestamp: formatted,
      sentAt: now.toISOString(),
      status: 'sent',
      attachment: options?.attachment,
    };
    setMessages((prev) => [...prev, newMsg]);

    window.setTimeout(() => {
      setMessages((prev) =>
        prev.map((m) =>
          m.id === msgId && m.status === 'sent' ? { ...m, status: 'delivered' } : m
        )
      );
    }, 750);

    window.setTimeout(() => {
      setMessages((prev) =>
        prev.map((m) =>
          m.id === msgId && m.status !== 'read' ? { ...m, status: 'read' } : m
        )
      );
    }, 2200);
  };

  const unreadNotifCount = notifications.filter((n) => n.unread).length;

  const markAllNotificationsRead = () => {
    setNotifications((prev) => prev.map((n) => ({ ...n, unread: false })));
  };

  const markNotificationRead = (id: string) => {
    setNotifications((prev) =>
      prev.map((n) => (n.id === id ? { ...n, unread: false } : n))
    );
  };

  const disconnectPartner = () => {
    setIsPartnerConnected(false);
    showToast('Partner disconnected.', 'muted');
  };

  const connectPartner = (name?: string) => {
    if (!isPartnerConnected) {
      setConnectedSinceMs(Date.now());
      setConnectedSinceLabel(
        new Date().toLocaleDateString('en-US', {
          month: 'long',
          day: 'numeric',
          year: 'numeric',
        })
      );
    }
    setIsPartnerConnected(true);
    if (name) setConnectedPartnerName(name);
    showToast('🎉 Partner connected! Your timeline is now shared.', 'success');
  };

  const acceptPendingRequest = (id: string) => {
    const req = pendingRequests.find((r) => r.id === id);
    setPendingRequests((prev) => prev.filter((r) => r.id !== id));
    if (!isPartnerConnected) {
      setConnectedSinceMs(Date.now());
      setConnectedSinceLabel(
        new Date().toLocaleDateString('en-US', {
          month: 'long',
          day: 'numeric',
          year: 'numeric',
        })
      );
    }
    setIsPartnerConnected(true);
    if (req) {
      setConnectedPartnerName(req.name);
      showToast(`You're now connected with ${req.name}! 🎉`, 'success');
    }
  };

  const declinePendingRequest = (id: string) => {
    setPendingRequests((prev) => prev.filter((r) => r.id !== id));
    showToast('Request declined', 'muted');
  };

  const addPendingRequest = (req: PendingPartnerRequest) => {
    setPendingRequests((prev) => [req, ...prev]);
    showToast('Connection request sent! 💌', 'success');
  };

  const toggleProfileSuggestion = (id: string) => {
    const target = profileSuggestions.find((a) => a.id === id);
    if (!target) return;
    const nextAdded = !target.isAdded;
    setProfileSuggestions((prev) =>
      prev.map((a) => (a.id === id ? { ...a, isAdded: nextAdded } : a))
    );
    if (nextAdded) {
      setPlans((prev) => [
        {
          id: `plan-${Date.now()}`,
          title: target.title,
          time: 'Planned',
          description: target.description,
          details: `Estimated duration: ${target.duration}`,
          iconName: 'event',
          color: target.color,
          status: 'pending',
          statusLabel: 'Planned',
          isRequest: false,
          proofStatus: 'none',
        },
        ...prev,
      ]);
      showToast(`📅 "${target.title}" added to your plans!`, 'success');
    } else {
      showToast('Activity removed from plans', 'muted');
    }
  };

  const shuffleProfileSuggestions = () => {
    setProfileSuggestions((prev) => [...prev].sort(() => Math.random() - 0.5));
    showToast('Refreshed suggestions for you ✨', 'primary');
  };

  const updateSettings: AppContextValue['updateSettings'] = (patch) => {
    setSettings((prev) => ({ ...prev, ...patch }));
  };

  const coupleGameStats = useMemo<CoupleGameStats>(() => {
    const completedPlansCount = plans.filter(
      (p) => !p.isRequest && (p.status === 'completed' || p.proofStatus === 'verified')
    ).length;
    const completedChallengesCount = challenges.filter(
      (c) => c.status === 'completed' || c.proofStatus === 'verified'
    ).length;
    const activitiesCompleted = completedPlansCount + completedChallengesCount;

    const verifiedProofsCount = moments.filter(
      (m) => m.proofStatus === 'verified'
    ).length;

    const plansImplemented = plans.filter((p) => !p.isRequest).length;
    const goalsAchieved = lifeGoals.filter(
      (g) => g.status === 'achieved' || g.proofStatus === 'verified'
    ).length;

    const malePlanAccepted = plans.filter(
      (p) => p.requestStatus === 'accepted' && p.requestedTo === 'male'
    ).length;
    const femalePlanAccepted = plans.filter(
      (p) => p.requestStatus === 'accepted' && p.requestedTo === 'female'
    ).length;

    const isChallengeAccepted = (status: ChallengeItem['status']) =>
      status === 'accepted' || status === 'proof_submitted' || status === 'completed';

    const maleChallengeAccepted = challenges.filter(
      (c) => isChallengeAccepted(c.status) && c.targetPartner === 'male'
    ).length;
    const femaleChallengeAccepted = challenges.filter(
      (c) => isChallengeAccepted(c.status) && c.targetPartner === 'female'
    ).length;

    const maleAcceptedCount = malePlanAccepted + maleChallengeAccepted;
    const femaleAcceptedCount = femalePlanAccepted + femaleChallengeAccepted;

    const rejectedPlans = plans.filter((p) => p.requestStatus === 'rejected').length;
    const rejectedChallenges = challenges.filter((c) => c.status === 'rejected').length;
    const totalAccepted = maleAcceptedCount + femaleAcceptedCount;
    const totalRejected = rejectedPlans + rejectedChallenges;

    // XP Calculation
    const xp =
      activitiesCompleted * 75 +
      verifiedProofsCount * 40 +
      goalsAchieved * 110 +
      lifeGoals.length * 25 +
      plansImplemented * 35 +
      totalAccepted * 45 +
      Math.min(120, Math.floor(totalHeartPulses / 3));

    const thresholds = [
      { level: 1, min: 0, max: 200, title: 'Spark Duo' },
      { level: 2, min: 200, max: 450, title: 'Synced Hearts' },
      { level: 3, min: 450, max: 750, title: 'Adventure Partners' },
      { level: 4, min: 750, max: 1100, title: 'Power Couple' },
      { level: 5, min: 1100, max: 1500, title: 'Dream Architects' },
    ];

    let level = 6;
    let rankTitle = 'Eternal Legends';
    let currentLevelFloorXp = 1500;
    let nextLevelXp = 1950;

    const matchedTier = thresholds.find((t) => xp < t.max);
    if (matchedTier) {
      level = matchedTier.level;
      rankTitle = matchedTier.title;
      currentLevelFloorXp = matchedTier.min;
      nextLevelXp = matchedTier.max;
    } else {
      const extraLevels = Math.floor((xp - 1500) / 450);
      level = 6 + extraLevels;
      currentLevelFloorXp = 1500 + extraLevels * 450;
      nextLevelXp = currentLevelFloorXp + 450;
    }

    const levelProgressPercent = Math.min(
      100,
      Math.max(
        4,
        Math.round(
          ((xp - currentLevelFloorXp) /
            Math.max(1, nextLevelXp - currentLevelFloorXp)) *
            100
        )
      )
    );

    // Compatibility Calculation (0 - 100%)
    const acceptanceRate =
      totalAccepted + totalRejected > 0
        ? totalAccepted / (totalAccepted + totalRejected)
        : 0.85;
    const balanceRatio =
      totalAccepted > 0
        ? 1 -
          Math.abs(maleAcceptedCount - femaleAcceptedCount) /
            Math.max(1, totalAccepted + 1)
        : 0.8;
    const proofTrust =
      moments.filter((m) => m.proofStatus).length > 0
        ? verifiedProofsCount / moments.filter((m) => m.proofStatus).length
        : 0.85;
    const goalMomentum = Math.min(1, (goalsAchieved + activitiesCompleted) / 5);

    const rawCompat = Math.round(
      52 +
        acceptanceRate * 18 +
        balanceRatio * 12 +
        proofTrust * 10 +
        goalMomentum * 8
    );
    const compatibilityPercent = isPartnerConnected
      ? Math.min(100, Math.max(55, rawCompat))
      : 0;

    const compatibilityTier =
      compatibilityPercent >= 92
        ? 'Unbreakable Bond'
        : compatibilityPercent >= 82
        ? 'Deep Harmony'
        : compatibilityPercent >= 70
        ? 'Strong Sync'
        : 'Growing Together';

    return {
      level,
      rankTitle,
      xp,
      currentLevelFloorXp,
      nextLevelXp,
      levelProgressPercent,
      activitiesCompleted,
      verifiedProofsCount,
      goalsAchieved,
      totalGoals: lifeGoals.length,
      plansImplemented,
      maleAcceptedCount,
      femaleAcceptedCount,
      compatibilityPercent,
      compatibilityTier,
    };
  }, [plans, challenges, lifeGoals, moments, totalHeartPulses, isPartnerConnected]);

  const enablePinLock = (newPin: string) => {
    if (!/^\d{4}$/.test(newPin)) return;
    setPinState({ enabled: true, pin: newPin });
    setIsAppLocked(false);
    showToast('🔒 4-digit PIN lock enabled!', 'success');
  };

  const disablePinLock = (currentPin: string) => {
    if (currentPin !== pinState.pin) return false;
    setPinState({ enabled: false, pin: '' });
    setIsAppLocked(false);
    showToast('PIN lock disabled.', 'muted');
    return true;
  };

  const changePinLock = (currentPin: string, newPin: string) => {
    if (currentPin !== pinState.pin || !/^\d{4}$/.test(newPin)) return false;
    setPinState({ enabled: true, pin: newPin });
    showToast('🔒 4-digit PIN updated!', 'success');
    return true;
  };

  const unlockWithPin = (enteredPin: string) => {
    if (!pinState.enabled || enteredPin === pinState.pin) {
      setIsAppLocked(false);
      return true;
    }
    return false;
  };

  const lockAppNow = () => {
    if (pinState.enabled && /^\d{4}$/.test(pinState.pin)) {
      setIsAppLocked(true);
    }
  };

  return (
    <AppContext.Provider
      value={{
        route,
        plansSubTab,
        setPlansSubTab,
        navigate,
        isAuthenticated,
        user,
        activeRole,
        signIn,
        signUp,
        completePhoneAuth,
        bypassLogin,
        signOut,
        updateProfile,
        moments,
        addMoment,
        updateMoment,
        deleteMoment,
        toggleMomentLike,
        addMomentComment,
        toggleMomentCommentLike,
        submitActivityProof,
        verifyProofMoment,
        dailyHeartCount,
        totalHeartPulses,
        sendDailyHeart,
        plans,
        suggestions,
        addPlan,
        requestPlanSchedule,
        respondToPlanRequest,
        markPlanDone,
        reschedulePlan,
        givePlanReason,
        shuffleSuggestions,
        flipSuggestion,
        challenges,
        challengeSuggestions,
        shuffleChallengeSuggestions,
        flipChallengeSuggestion,
        createChallenge,
        respondToChallenge,
        lifeGoals,
        createLifeGoal,
        toggleLifeGoalVisibility,
        coupleGameStats,
        messages,
        sendMessage,
        notifications,
        unreadNotifCount,
        markAllNotificationsRead,
        markNotificationRead,
        isPartnerConnected,
        connectedPartnerName,
        connectedSinceMs,
        connectedSinceLabel,
        disconnectPartner,
        connectPartner,
        pendingRequests,
        acceptPendingRequest,
        declinePendingRequest,
        addPendingRequest,
        profileSuggestions,
        toggleProfileSuggestion,
        shuffleProfileSuggestions,
        settings,
        updateSettings,
        pinEnabled: pinState.enabled,
        isAppLocked,
        enablePinLock,
        disablePinLock,
        changePinLock,
        unlockWithPin,
        lockAppNow,
        toast,
        showToast,
      }}
    >
      {children}
    </AppContext.Provider>
  );
};

export const useApp = () => {
  const ctx = useContext(AppContext);
  if (!ctx) throw new Error('useApp must be used inside AppProvider');
  return ctx;
};
