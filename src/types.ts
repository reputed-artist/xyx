export type AppRoute =
  | 'auth'
  | 'home'
  | 'connect'
  | 'chat'
  | 'profile'
  | 'coupleLevel'
  | 'plans'
  | 'notifications';

export type BadgeStatus = 'active' | 'pending' | 'completed' | 'warning' | 'info';

export type PartnerRole = 'male' | 'female';

export type ProofStatus = 'none' | 'pending_verification' | 'verified' | 'rejected';

export interface UserProfile {
  id: string;
  email: string;
  username: string;
  displayName: string;
  gender: 'male' | 'female' | 'non-binary' | 'prefer-not-to-say';
  avatarUrl: string;
  backgroundPictureUrl: string;
  statusLine: string;
  bio: string;
}

export interface MomentComment {
  id: string;
  authorRole: PartnerRole;
  authorName: string;
  authorAvatarUrl: string;
  text: string;
  createdAt: string;
  likeCount: number;
  likedByRoles: PartnerRole[];
  replies?: MomentComment[];
}

export interface Moment {
  id: string;
  userId: string;
  authorName: string;
  authorAvatarUrl: string;
  text: string;
  imageUrl?: string;
  imageUrls?: string[];
  videoUrl?: string;
  videoName?: string;
  heartCount: number;
  createdAt: string;
  isLiked: boolean;
  comments?: MomentComment[];
  // Proof of activity linkage
  linkedType?: 'plan' | 'challenge' | 'goal';
  linkedId?: string;
  linkedTitle?: string;
  proofStatus?: Exclude<ProofStatus, 'none'>;
  proofSubmittedBy?: PartnerRole;
  proofTimestamp?: string;
  proofLocation?: string;
  proofRejectionReason?: string;
}

export interface PlanItem {
  id: string;
  title: string;
  time: string;
  description: string;
  details: string;
  iconName:
    | 'walk'
    | 'dinner'
    | 'movie'
    | 'hike'
    | 'stars'
    | 'coffee'
    | 'sun'
    | 'brush'
    | 'landscape'
    | 'puzzle'
    | 'event';
  color: string;
  status: BadgeStatus;
  statusLabel: string;
  reasonNote?: string;
  // Plan schedule request support
  isRequest?: boolean;
  requestStatus?: 'pending' | 'accepted' | 'rejected';
  requestedBy?: PartnerRole;
  requestedTo?: PartnerRole;
  rejectionReason?: string;
  // Activity completion proof
  proofStatus?: ProofStatus;
  proofMomentId?: string;
}

export interface ChallengeItem {
  id: string;
  title: string;
  description: string;
  scheduledTime: string;
  rewardOrStake: string;
  createdBy: PartnerRole;
  targetPartner: PartnerRole;
  status: 'pending' | 'accepted' | 'rejected' | 'proof_submitted' | 'completed';
  rejectionReason?: string;
  proofStatus: ProofStatus;
  proofMomentId?: string;
  color: string;
}

export interface ChallengeSuggestion {
  id: string;
  title: string;
  summary: string;
  details: string;
  rewardOrStake: string;
  category: string;
  color: string;
}

export interface LifeGoalItem {
  id: string;
  title: string;
  category: 'Travel' | 'Milestone' | 'Adventure' | 'Finance' | 'Habit';
  targetDate: string;
  description: string;
  createdBy: PartnerRole;
  visibility: 'open' | 'surprise';
  status: 'active' | 'proof_submitted' | 'achieved';
  proofStatus: ProofStatus;
  proofMomentId?: string;
  color: string;
}

export type ChatMessageStatus = 'sent' | 'delivered' | 'read';

export type ChatAttachmentType = 'image' | 'video' | 'music' | 'document' | 'contact' | 'voice';

export interface ChatAttachment {
  type: ChatAttachmentType;
  title: string;
  subtitle?: string;
  url?: string;
  durationSec?: number;
}

export interface ChatMessage {
  id: string;
  sender: 'you' | 'partner';
  text: string;
  timestamp: string;
  sentAt: string;
  status?: ChatMessageStatus;
  attachment?: ChatAttachment;
}

export interface NotificationItem {
  id: string;
  title: string;
  subtitle: string;
  type: 'heart' | 'moment' | 'like' | 'activity' | 'message' | 'anniversary';
  color: string;
  unread: boolean;
}

export interface PendingPartnerRequest {
  id: string;
  name: string;
  phone: string;
  imageUrl: string;
  sentTime: string;
  message: string;
}

export interface SuggestedProfileActivity {
  id: string;
  title: string;
  description: string;
  iconName: 'yoga' | 'cook' | 'star' | 'mail';
  color: string;
  duration: string;
  badgeStatus: BadgeStatus;
  badgeLabel: string;
  isAdded: boolean;
}
