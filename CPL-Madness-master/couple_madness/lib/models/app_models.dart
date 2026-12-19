import 'dart:typed_data';
import 'package:flutter/material.dart';

enum AppRoute { auth, home, connect, chat, profile, coupleLevel, plans, notifications }

enum PlansSubTab { scheduled, requests, challenges, goals, suggestions }

enum BadgeStatus { active, pending, completed, warning, info }

enum PartnerRole { male, female }

enum ProofStatus { none, pendingVerification, verified, rejected }

enum LinkedActivityType { plan, challenge, goal }

enum GoalVisibility { open, surprise }

enum PlanRequestStatus { pending, accepted, rejected }

enum ChallengeStatus { pending, accepted, rejected, proofSubmitted, completed }

enum LifeGoalStatus { active, proofSubmitted, achieved }

class UserProfile {
  final String id;
  final String email;
  final String phone;
  final String dob;
  final String username;
  final String displayName;
  final String gender;
  final String avatarUrl;
  final Uint8List? avatarBytes;
  final String backgroundPictureUrl;
  final Uint8List? coverBytes;
  final String statusLine;
  final String bio;

  const UserProfile({
    required this.id,
    required this.email,
    this.phone = '',
    this.dob = '',
    required this.username,
    required this.displayName,
    required this.gender,
    required this.avatarUrl,
    this.avatarBytes,
    required this.backgroundPictureUrl,
    this.coverBytes,
    required this.statusLine,
    required this.bio,
  });

  UserProfile copyWith({
    String? id,
    String? email,
    String? phone,
    String? dob,
    String? username,
    String? displayName,
    String? gender,
    String? avatarUrl,
    Uint8List? avatarBytes,
    String? backgroundPictureUrl,
    Uint8List? coverBytes,
    String? statusLine,
    String? bio,
  }) {
    return UserProfile(
      id: id ?? this.id,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      dob: dob ?? this.dob,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      gender: gender ?? this.gender,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      avatarBytes: avatarBytes ?? this.avatarBytes,
      backgroundPictureUrl: backgroundPictureUrl ?? this.backgroundPictureUrl,
      coverBytes: coverBytes ?? this.coverBytes,
      statusLine: statusLine ?? this.statusLine,
      bio: bio ?? this.bio,
    );
  }
}

class MomentComment {
  final String id;
  final PartnerRole authorRole;
  final String authorName;
  final String authorAvatarUrl;
  final String text;
  final DateTime createdAt;
  final int likeCount;
  final List<PartnerRole> likedByRoles;
  final List<MomentComment> replies;

  const MomentComment({
    required this.id,
    required this.authorRole,
    required this.authorName,
    required this.authorAvatarUrl,
    required this.text,
    required this.createdAt,
    this.likeCount = 0,
    this.likedByRoles = const [],
    this.replies = const [],
  });

  MomentComment copyWith({
    int? likeCount,
    List<PartnerRole>? likedByRoles,
    List<MomentComment>? replies,
  }) {
    return MomentComment(
      id: id,
      authorRole: authorRole,
      authorName: authorName,
      authorAvatarUrl: authorAvatarUrl,
      text: text,
      createdAt: createdAt,
      likeCount: likeCount ?? this.likeCount,
      likedByRoles: likedByRoles ?? this.likedByRoles,
      replies: replies ?? this.replies,
    );
  }
}

class MomentItem {
  final String id;
  final String userId;
  final String authorName;
  final String authorAvatarUrl;
  final String text;
  final String? imageUrl;
  final List<String> imageUrls;
  final Uint8List? imageBytes;
  final List<Uint8List> imageBytesList;
  final String? videoPath;
  final String? videoName;
  final int heartCount;
  final DateTime createdAt;
  final bool isLiked;
  final List<MomentComment> comments;
  final LinkedActivityType? linkedType;
  final String? linkedId;
  final String? linkedTitle;
  final ProofStatus? proofStatus;
  final PartnerRole? proofSubmittedBy;
  final String? proofTimestamp;
  final String? proofLocation;
  final String? proofRejectionReason;

  const MomentItem({
    required this.id,
    required this.userId,
    required this.authorName,
    required this.authorAvatarUrl,
    required this.text,
    this.imageUrl,
    this.imageUrls = const [],
    this.imageBytes,
    this.imageBytesList = const [],
    this.videoPath,
    this.videoName,
    required this.heartCount,
    required this.createdAt,
    required this.isLiked,
    this.comments = const [],
    this.linkedType,
    this.linkedId,
    this.linkedTitle,
    this.proofStatus,
    this.proofSubmittedBy,
    this.proofTimestamp,
    this.proofLocation,
    this.proofRejectionReason,
  });

  MomentItem copyWith({
    String? text,
    String? imageUrl,
    bool clearImageUrl = false,
    List<String>? imageUrls,
    Uint8List? imageBytes,
    bool clearImageBytes = false,
    List<Uint8List>? imageBytesList,
    String? videoPath,
    bool clearVideoPath = false,
    String? videoName,
    bool clearVideoName = false,
    int? heartCount,
    bool? isLiked,
    List<MomentComment>? comments,
    LinkedActivityType? linkedType,
    String? linkedId,
    String? linkedTitle,
    bool clearLinkedActivity = false,
    ProofStatus? proofStatus,
    PartnerRole? proofSubmittedBy,
    String? proofTimestamp,
    String? proofLocation,
    String? proofRejectionReason,
    bool clearRejectionReason = false,
  }) {
    return MomentItem(
      id: id,
      userId: userId,
      authorName: authorName,
      authorAvatarUrl: authorAvatarUrl,
      text: text ?? this.text,
      imageUrl: clearImageUrl ? null : (imageUrl ?? this.imageUrl),
      imageUrls: imageUrls ?? this.imageUrls,
      imageBytes: clearImageBytes ? null : (imageBytes ?? this.imageBytes),
      imageBytesList: imageBytesList ?? this.imageBytesList,
      videoPath: clearVideoPath ? null : (videoPath ?? this.videoPath),
      videoName: clearVideoName ? null : (videoName ?? this.videoName),
      heartCount: heartCount ?? this.heartCount,
      createdAt: createdAt,
      isLiked: isLiked ?? this.isLiked,
      comments: comments ?? this.comments,
      linkedType: clearLinkedActivity ? null : (linkedType ?? this.linkedType),
      linkedId: clearLinkedActivity ? null : (linkedId ?? this.linkedId),
      linkedTitle:
          clearLinkedActivity ? null : (linkedTitle ?? this.linkedTitle),
      proofStatus:
          clearLinkedActivity ? null : (proofStatus ?? this.proofStatus),
      proofSubmittedBy: clearLinkedActivity
          ? null
          : (proofSubmittedBy ?? this.proofSubmittedBy),
      proofTimestamp:
          clearLinkedActivity ? null : (proofTimestamp ?? this.proofTimestamp),
      proofLocation:
          clearLinkedActivity ? null : (proofLocation ?? this.proofLocation),
      proofRejectionReason: clearRejectionReason
          ? null
          : (proofRejectionReason ?? this.proofRejectionReason),
    );
  }
}

class PlanItem {
  final String id;
  final String title;
  final String time;
  final String description;
  final String details;
  final String iconName;
  final Color color;
  final BadgeStatus status;
  final String statusLabel;
  final String? reasonNote;
  final bool isRequest;
  final PlanRequestStatus? requestStatus;
  final PartnerRole? requestedBy;
  final PartnerRole? requestedTo;
  final String? rejectionReason;
  final ProofStatus proofStatus;
  final String? proofMomentId;

  const PlanItem({
    required this.id,
    required this.title,
    required this.time,
    required this.description,
    required this.details,
    required this.iconName,
    required this.color,
    required this.status,
    required this.statusLabel,
    this.reasonNote,
    this.isRequest = false,
    this.requestStatus,
    this.requestedBy,
    this.requestedTo,
    this.rejectionReason,
    this.proofStatus = ProofStatus.none,
    this.proofMomentId,
  });

  PlanItem copyWith({
    String? time,
    BadgeStatus? status,
    String? statusLabel,
    String? reasonNote,
    bool? isRequest,
    PlanRequestStatus? requestStatus,
    String? rejectionReason,
    ProofStatus? proofStatus,
    String? proofMomentId,
  }) {
    return PlanItem(
      id: id,
      title: title,
      time: time ?? this.time,
      description: description,
      details: details,
      iconName: iconName,
      color: color,
      status: status ?? this.status,
      statusLabel: statusLabel ?? this.statusLabel,
      reasonNote: reasonNote ?? this.reasonNote,
      isRequest: isRequest ?? this.isRequest,
      requestStatus: requestStatus ?? this.requestStatus,
      requestedBy: requestedBy,
      requestedTo: requestedTo,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      proofStatus: proofStatus ?? this.proofStatus,
      proofMomentId: proofMomentId ?? this.proofMomentId,
    );
  }
}

class ChallengeItem {
  final String id;
  final String title;
  final String description;
  final String scheduledTime;
  final String rewardOrStake;
  final PartnerRole createdBy;
  final PartnerRole targetPartner;
  final ChallengeStatus status;
  final String? rejectionReason;
  final ProofStatus proofStatus;
  final String? proofMomentId;
  final Color color;

  const ChallengeItem({
    required this.id,
    required this.title,
    required this.description,
    required this.scheduledTime,
    required this.rewardOrStake,
    required this.createdBy,
    required this.targetPartner,
    required this.status,
    this.rejectionReason,
    required this.proofStatus,
    this.proofMomentId,
    required this.color,
  });

  ChallengeItem copyWith({
    ChallengeStatus? status,
    String? rejectionReason,
    bool clearRejectionReason = false,
    ProofStatus? proofStatus,
    String? proofMomentId,
  }) {
    return ChallengeItem(
      id: id,
      title: title,
      description: description,
      scheduledTime: scheduledTime,
      rewardOrStake: rewardOrStake,
      createdBy: createdBy,
      targetPartner: targetPartner,
      status: status ?? this.status,
      rejectionReason: clearRejectionReason
          ? null
          : (rejectionReason ?? this.rejectionReason),
      proofStatus: proofStatus ?? this.proofStatus,
      proofMomentId: proofMomentId ?? this.proofMomentId,
      color: color,
    );
  }
}

class ChallengeSuggestion {
  final String id;
  final String title;
  final String summary;
  final String details;
  final String rewardOrStake;
  final String category;
  final Color color;

  const ChallengeSuggestion({
    required this.id,
    required this.title,
    required this.summary,
    required this.details,
    required this.rewardOrStake,
    required this.category,
    required this.color,
  });
}

class LifeGoalItem {
  final String id;
  final String title;
  final String category;
  final String targetDate;
  final String description;
  final PartnerRole createdBy;
  final GoalVisibility visibility;
  final LifeGoalStatus status;
  final ProofStatus proofStatus;
  final String? proofMomentId;
  final Color color;

  const LifeGoalItem({
    required this.id,
    required this.title,
    required this.category,
    required this.targetDate,
    required this.description,
    required this.createdBy,
    required this.visibility,
    required this.status,
    required this.proofStatus,
    this.proofMomentId,
    required this.color,
  });

  LifeGoalItem copyWith({
    GoalVisibility? visibility,
    LifeGoalStatus? status,
    ProofStatus? proofStatus,
    String? proofMomentId,
  }) {
    return LifeGoalItem(
      id: id,
      title: title,
      category: category,
      targetDate: targetDate,
      description: description,
      createdBy: createdBy,
      visibility: visibility ?? this.visibility,
      status: status ?? this.status,
      proofStatus: proofStatus ?? this.proofStatus,
      proofMomentId: proofMomentId ?? this.proofMomentId,
      color: color,
    );
  }
}

enum ChatMessageStatus { sent, delivered, read }

enum ChatAttachmentType { image, video, music, document, contact, voice }

class ChatAttachment {
  final ChatAttachmentType type;
  final String title;
  final String? subtitle;
  final Uint8List? imageBytes;
  final int? durationSec;
  final String? filePath;
  final String? fileExt;

  const ChatAttachment({
    required this.type,
    required this.title,
    this.subtitle,
    this.imageBytes,
    this.durationSec,
    this.filePath,
    this.fileExt,
  });
}

class ChatMessage {
  final String id;
  final bool isFromYou;
  final String text;
  final String timestamp;
  final DateTime sentAt;
  final ChatMessageStatus? status;
  final ChatAttachment? attachment;

  const ChatMessage({
    required this.id,
    required this.isFromYou,
    required this.text,
    required this.timestamp,
    required this.sentAt,
    this.status,
    this.attachment,
  });

  ChatMessage copyWith({ChatMessageStatus? status}) {
    return ChatMessage(
      id: id,
      isFromYou: isFromYou,
      text: text,
      timestamp: timestamp,
      sentAt: sentAt,
      status: status ?? this.status,
      attachment: attachment,
    );
  }
}

class NotificationItem {
  final String id;
  final String title;
  final String subtitle;
  final String type;
  final Color color;
  final bool unread;

  const NotificationItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.type,
    required this.color,
    required this.unread,
  });

  NotificationItem copyWith({bool? unread}) {
    return NotificationItem(
      id: id,
      title: title,
      subtitle: subtitle,
      type: type,
      color: color,
      unread: unread ?? this.unread,
    );
  }
}

class PendingPartnerRequest {
  final String id;
  final String name;
  final String phone;
  final String imageUrl;
  final String sentTime;
  final String message;

  const PendingPartnerRequest({
    required this.id,
    required this.name,
    required this.phone,
    required this.imageUrl,
    required this.sentTime,
    required this.message,
  });
}

class SuggestedProfileActivity {
  final String id;
  final String title;
  final String description;
  final String iconName;
  final Color color;
  final String duration;
  final BadgeStatus badgeStatus;
  final String badgeLabel;
  final bool isAdded;

  const SuggestedProfileActivity({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
    required this.color,
    required this.duration,
    required this.badgeStatus,
    required this.badgeLabel,
    required this.isAdded,
  });

  SuggestedProfileActivity copyWith({bool? isAdded}) {
    return SuggestedProfileActivity(
      id: id,
      title: title,
      description: description,
      iconName: iconName,
      color: color,
      duration: duration,
      badgeStatus: badgeStatus,
      badgeLabel: badgeLabel,
      isAdded: isAdded ?? this.isAdded,
    );
  }
}

class CoupleGameStats {
  final int level;
  final String rankTitle;
  final int xp;
  final int currentLevelFloorXp;
  final int nextLevelXp;
  final int levelProgressPercent;
  final int activitiesCompleted;
  final int verifiedProofsCount;
  final int goalsAchieved;
  final int totalGoals;
  final int plansImplemented;
  final int maleAcceptedCount;
  final int femaleAcceptedCount;
  final int compatibilityPercent;
  final String compatibilityTier;

  const CoupleGameStats({
    required this.level,
    required this.rankTitle,
    required this.xp,
    required this.currentLevelFloorXp,
    required this.nextLevelXp,
    required this.levelProgressPercent,
    required this.activitiesCompleted,
    required this.verifiedProofsCount,
    required this.goalsAchieved,
    required this.totalGoals,
    required this.plansImplemented,
    required this.maleAcceptedCount,
    required this.femaleAcceptedCount,
    required this.compatibilityPercent,
    required this.compatibilityTier,
  });
}
