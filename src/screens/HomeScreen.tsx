import React, { useEffect, useRef, useState } from 'react';
import {
  Bell,
  CheckCircle2,
  Coffee,
  Compass,
  Film,
  Flame,
  Footprints,
  Heart,
  ImagePlus,
  MapPin,
  MessageCircle,
  MoreHorizontal,
  Send,
  ShieldCheck,
  Sparkles,
  ThumbsUp,
  Utensils,
  XCircle,
} from 'lucide-react';
import { useApp } from '../context/AppContext';
import { PlanItem } from '../types';
import { StatusBadge } from '../components/StatusBadge';
import { AddMomentModal } from '../components/AddMomentModal';

function formatTimeAgo(iso: string): string {
  const diffMs = Date.now() - new Date(iso).getTime();
  const mins = Math.floor(diffMs / 60000);
  if (mins < 1) return 'Just now';
  if (mins < 60) return `${mins}m ago`;
  const hrs = Math.floor(mins / 60);
  if (hrs < 24) return `${hrs}h ago`;
  const days = Math.floor(hrs / 24);
  if (days < 7) return `${days}d ago`;
  return `${Math.floor(days / 7)}w ago`;
}

function PlanIcon({ name, color }: { name: PlanItem['iconName']; color: string }) {
  const props = { className: 'w-4 h-4', style: { color } };
  switch (name) {
    case 'walk':
      return <Footprints {...props} />;
    case 'dinner':
      return <Utensils {...props} />;
    case 'movie':
      return <Film {...props} />;
    case 'hike':
      return <Compass {...props} />;
    case 'coffee':
      return <Coffee {...props} />;
    default:
      return <Sparkles {...props} />;
  }
}

export const HomeScreen: React.FC = () => {
  const {
    user,
    activeRole,
    moments,
    toggleMomentLike,
    addMomentComment,
    toggleMomentCommentLike,
    verifyProofMoment,
    plans,
    challenges,
    unreadNotifCount,
    navigate,
    dailyHeartCount,
    sendDailyHeart,
    connectedPartnerName,
  } = useApp();

  const [showAddMoment, setShowAddMoment] = useState(false);
  const [heartWaveKey, setHeartWaveKey] = useState(0);
  const [showHeartBanner, setShowHeartBanner] = useState(false);
  const [poppedMomentId, setPoppedMomentId] = useState<string | null>(null);
  const [rejectingMomentId, setRejectingMomentId] = useState<string | null>(null);
  const [rejectReason, setRejectReason] = useState('');
  const [openCommentsByMoment, setOpenCommentsByMoment] = useState<Record<string, boolean>>({});
  const [commentDraftByMoment, setCommentDraftByMoment] = useState<Record<string, string>>({});
  const [replyTargetByMoment, setReplyTargetByMoment] = useState<
    Record<string, { commentId: string; authorName: string } | null>
  >({});
  const hideTimerRef = useRef<number | null>(null);

  useEffect(() => {
    return () => {
      if (hideTimerRef.current) window.clearTimeout(hideTimerRef.current);
    };
  }, []);

  const handleHeartFabTap = () => {
    sendDailyHeart();
    setHeartWaveKey((k) => k + 1);
    setShowHeartBanner(true);
    if (hideTimerRef.current) window.clearTimeout(hideTimerRef.current);
    hideTimerRef.current = window.setTimeout(() => {
      setShowHeartBanner(false);
    }, 3000);
  };

  const handleLikeMoment = (id: string) => {
    toggleMomentLike(id);
    setPoppedMomentId(id);
    window.setTimeout(() => setPoppedMomentId((cur) => (cur === id ? null : cur)), 350);
  };

  const partnerFirstName = connectedPartnerName.split(' ')[0] || 'Priya';
  const scheduledPlans = plans.filter((p) => !p.isRequest);
  const scheduledChallenges = challenges.filter(
    (c) => c.status === 'accepted' || c.status === 'proof_submitted' || c.status === 'completed'
  );
  const pendingRequestCount = plans.filter(
    (p) => p.isRequest && p.requestStatus === 'pending'
  ).length;

  return (
    <div className="min-h-screen bg-[#FDF8F8] pb-28 md:pb-12 md:pl-22">
      {/* Top Gradient App Bar */}
      <header className="sticky top-0 z-20 bg-gradient-to-r from-[#E8445A] to-[#C0392B] text-white shadow-sm">
        <div className="max-w-5xl mx-auto h-14 px-4 flex items-center justify-between">
          <div className="flex items-center gap-2">
            <Heart className="w-[22px] h-[22px] text-white" fill="currentColor" />
            <span className="text-[18px] font-bold tracking-tight">CoupleMadness</span>
          </div>

          <div className="flex items-center gap-2.5">
            <button
              type="button"
              onClick={() => setShowAddMoment(true)}
              className="flex items-center gap-1.5 px-3 py-1.5 rounded-full bg-white/20 hover:bg-white/30 text-white text-[12px] font-semibold transition-colors cursor-pointer"
            >
              <ImagePlus className="w-4 h-4" />
              <span>Moment</span>
            </button>

            <button
              type="button"
              onClick={() => navigate('notifications')}
              aria-label="Notifications"
              className="relative w-9 h-9 rounded-full flex items-center justify-center hover:bg-white/15 transition-colors cursor-pointer"
            >
              <Bell className="w-5 h-5" />
              {unreadNotifCount > 0 && (
                <span className="absolute top-1 right-1 w-4 h-4 rounded-full bg-amber-400 border-[1.5px] border-[#E8445A] text-[9px] font-bold text-white flex items-center justify-center">
                  {unreadNotifCount}
                </span>
              )}
            </button>
          </div>
        </div>
      </header>

      <main className="max-w-5xl mx-auto">
        {/* Today's Plans Strip */}
        <section className="pt-4">
          <div className="px-4 flex items-center justify-between mb-2 gap-2">
            <h2 className="text-[15px] font-bold text-[#1A1A2E]">Today&apos;s Plans</h2>
            <button
              type="button"
              onClick={() =>
                navigate('plans', {
                  plansTab: pendingRequestCount > 0 ? 'requests' : 'scheduled',
                })
              }
              className="text-[13px] font-semibold text-[#E8445A] hover:underline cursor-pointer"
            >
              See all{pendingRequestCount > 0 ? ` (${pendingRequestCount})` : ''}
            </button>
          </div>

          <div className="flex gap-2.5 overflow-x-auto no-scrollbar px-4 pb-2">
            {scheduledPlans.slice(0, 4).map((plan) => (
              <button
                key={plan.id}
                type="button"
                onClick={() => navigate('plans', { plansTab: 'scheduled' })}
                style={{ borderLeftColor: plan.color }}
                className="shrink-0 w-[184px] text-left bg-white rounded-[14px] p-3 border-l-[3px] shadow-[0_3px_10px_rgba(0,0,0,0.06)] hover:shadow-md transition-shadow cursor-pointer"
              >
                <div className="flex items-center justify-between mb-2">
                  <div
                    className="w-7 h-7 rounded-lg flex items-center justify-center"
                    style={{ backgroundColor: `${plan.color}20` }}
                  >
                    <PlanIcon name={plan.iconName} color={plan.color} />
                  </div>
                  <StatusBadge label={plan.statusLabel} status={plan.status} size="sm" />
                </div>
                <p className="text-[12px] font-semibold text-[#1A1A2E] line-clamp-2 leading-snug">
                  {plan.title}
                </p>
                <p className="text-[10px] text-[#9E9E9E] mt-1">{plan.time}</p>
              </button>
            ))}

            {scheduledChallenges.map((ch) => (
              <button
                key={ch.id}
                type="button"
                onClick={() => navigate('plans', { plansTab: 'scheduled' })}
                style={{ borderLeftColor: ch.color }}
                className="shrink-0 w-[184px] text-left bg-white rounded-[14px] p-3 border-l-[3px] shadow-[0_3px_10px_rgba(0,0,0,0.06)] hover:shadow-md transition-shadow cursor-pointer"
              >
                <div className="flex items-center justify-between mb-2">
                  <div
                    className="w-7 h-7 rounded-lg flex items-center justify-center"
                    style={{ backgroundColor: `${ch.color}20` }}
                  >
                    <Flame className="w-4 h-4" style={{ color: ch.color }} />
                  </div>
                  <StatusBadge
                    label={
                      ch.status === 'completed'
                        ? 'Verified'
                        : ch.status === 'proof_submitted'
                        ? 'Proof Sent'
                        : 'Challenge'
                    }
                    status={
                      ch.status === 'completed'
                        ? 'active'
                        : ch.status === 'proof_submitted'
                        ? 'pending'
                        : 'info'
                    }
                    size="sm"
                  />
                </div>
                <p className="text-[12px] font-semibold text-[#1A1A2E] line-clamp-2 leading-snug">
                  {ch.title}
                </p>
                <p className="text-[10px] text-[#9E9E9E] mt-1">{ch.scheduledTime}</p>
              </button>
            ))}
          </div>
        </section>

        {/* Timeline Section */}
        <section className="px-4 pt-3">
          <div className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-lg bg-[#E8445A]/[0.08] text-[#E8445A] mb-3">
            <Sparkles className="w-4 h-4" />
            <span className="text-[13px] font-bold">Timeline</span>
          </div>

          {moments.length === 0 ? (
            <div className="bg-white rounded-2xl p-10 text-center shadow-sm">
              <ImagePlus className="w-12 h-12 text-[#9E9E9E] mx-auto mb-3" />
              <p className="text-[17px] font-semibold text-[#1A1A2E]">No moments yet</p>
              <p className="text-[13px] text-[#6B7280] mt-1">
                Share your first moment with your partner!
              </p>
            </div>
          ) : (
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              {moments.map((moment) => {
                const isYou = moment.userId === user.id || moment.authorName === 'You';
                const canVerifyProof =
                  moment.proofStatus === 'pending_verification' &&
                  moment.proofSubmittedBy !== activeRole;

                return (
                  <article
                    key={moment.id}
                    style={{ borderLeftColor: isYou ? '#9B59B6' : '#E8445A' }}
                    className="bg-white rounded-2xl border-l-[3px] shadow-[0_4px_12px_rgba(0,0,0,0.06)] overflow-hidden flex flex-col"
                  >
                    <div className="px-3.5 pt-3.5 pb-2.5 flex items-center justify-between">
                      <div className="flex items-center gap-2.5">
                        <img
                          src={moment.authorAvatarUrl}
                          alt={moment.authorName}
                          className="w-10 h-10 rounded-full object-cover bg-[#FFF5F6]"
                        />
                        <div>
                          <p className="text-[14px] font-semibold text-[#1A1A2E] leading-tight">
                            {isYou ? 'You' : 'Partner'}
                          </p>
                          <p className="text-[11px] text-[#9E9E9E]">
                            {formatTimeAgo(moment.createdAt)}
                          </p>
                        </div>
                      </div>
                      <button
                        type="button"
                        aria-label="More options"
                        className="w-8 h-8 rounded-full flex items-center justify-center text-[#9E9E9E] hover:bg-[#FAFAFA]"
                      >
                        <MoreHorizontal className="w-4 h-4" />
                      </button>
                    </div>

                    {moment.imageUrls && moment.imageUrls.length > 1 ? (
                      <div className="flex gap-1.5 overflow-x-auto no-scrollbar px-3.5">
                        {moment.imageUrls.map((url, imgIdx) => (
                          <img
                            key={`${moment.id}-img-${imgIdx}`}
                            src={url}
                            alt={`${moment.text || 'Shared moment'} ${imgIdx + 1}`}
                            className="w-56 h-52 shrink-0 object-cover rounded-xl"
                          />
                        ))}
                      </div>
                    ) : moment.imageUrl ? (
                      <img
                        src={moment.imageUrl}
                        alt={moment.text || 'Shared moment'}
                        className="w-full h-52 object-cover"
                      />
                    ) : null}

                    {moment.videoName && (
                      <div className="mx-3.5 my-1 p-3 rounded-xl bg-[#9B59B6]/10 text-[#9B59B6] text-[12px] font-medium">
                        🎬 Video clip: {moment.videoName}
                      </div>
                    )}

                    {/* Activity Proof Verification Strip */}
                    {moment.linkedTitle && (
                      <div className="mx-3.5 mt-3 p-2.5 rounded-xl bg-[#FFF5F6] border border-[#E8445A]/15 space-y-1.5">
                        <div className="flex items-center justify-between gap-2">
                          <span className="inline-flex items-center gap-1 text-[11px] font-bold text-[#1A1A2E] truncate">
                            <ShieldCheck className="w-3.5 h-3.5 text-[#E8445A] shrink-0" />
                            Proof: {moment.linkedTitle}
                          </span>
                          <StatusBadge
                            label={
                              moment.proofStatus === 'verified'
                                ? 'Verified Done'
                                : moment.proofStatus === 'rejected'
                                ? 'Declined'
                                : 'Awaiting Check'
                            }
                            status={
                              moment.proofStatus === 'verified'
                                ? 'active'
                                : moment.proofStatus === 'rejected'
                                ? 'warning'
                                : 'pending'
                            }
                            size="sm"
                          />
                        </div>

                        {(moment.proofLocation || moment.proofTimestamp) && (
                          <p className="text-[11px] text-[#6B7280] flex items-center gap-1">
                            <MapPin className="w-3 h-3 text-[#9B59B6]" />
                            <span>
                              {[moment.proofLocation, moment.proofTimestamp]
                                .filter(Boolean)
                                .join(' · ')}
                            </span>
                          </p>
                        )}

                        {moment.proofRejectionReason && (
                          <p className="text-[11px] text-[#E74C3C] font-medium">
                            Feedback: {moment.proofRejectionReason}
                          </p>
                        )}

                        {canVerifyProof && (
                          <div className="pt-1 space-y-2">
                            <div className="flex items-center gap-2">
                              <button
                                type="button"
                                onClick={() => verifyProofMoment(moment.id, true)}
                                className="flex-1 py-1.5 rounded-lg bg-[#27AE60] text-white text-[11px] font-semibold flex items-center justify-center gap-1 cursor-pointer"
                              >
                                <CheckCircle2 className="w-3.5 h-3.5" />
                                <span>Verify &amp; Accept</span>
                              </button>
                              <button
                                type="button"
                                onClick={() => {
                                  setRejectingMomentId(
                                    rejectingMomentId === moment.id ? null : moment.id
                                  );
                                  setRejectReason('');
                                }}
                                className="flex-1 py-1.5 rounded-lg bg-[#E74C3C]/10 text-[#E74C3C] text-[11px] font-semibold flex items-center justify-center gap-1 cursor-pointer"
                              >
                                <XCircle className="w-3.5 h-3.5" />
                                <span>Decline Proof</span>
                              </button>
                            </div>

                            {rejectingMomentId === moment.id && (
                              <div className="flex items-center gap-1.5">
                                <input
                                  type="text"
                                  value={rejectReason}
                                  onChange={(e) => setRejectReason(e.target.value)}
                                  placeholder="Why reject? (e.g. upload photo together)"
                                  className="flex-1 px-2.5 py-1.5 rounded-lg bg-white border border-[#E0E0E0] text-[11px]"
                                />
                                <button
                                  type="button"
                                  onClick={() => {
                                    verifyProofMoment(moment.id, false, rejectReason);
                                    setRejectingMomentId(null);
                                  }}
                                  className="px-2.5 py-1.5 rounded-lg bg-[#E74C3C] text-white text-[11px] font-semibold cursor-pointer"
                                >
                                  Send
                                </button>
                              </div>
                            )}
                          </div>
                        )}
                      </div>
                    )}

                    {moment.text && (
                      <p className="px-3.5 pt-3 text-[13px] text-[#1A1A2E] leading-relaxed flex-1">
                        {moment.text}
                      </p>
                    )}

                    <div className="px-2.5 py-2.5 flex items-center gap-2">
                      <button
                        type="button"
                        onClick={() => handleLikeMoment(moment.id)}
                        className="flex items-center gap-1.5 px-2 py-1.5 rounded-lg hover:bg-[#FFF5F6] transition-colors cursor-pointer"
                      >
                        <Heart
                          className={`w-5 h-5 transition-transform ${
                            poppedMomentId === moment.id ? 'animate-heart-pop' : ''
                          } ${moment.isLiked ? 'text-[#E8445A]' : 'text-[#9E9E9E]'}`}
                          fill={moment.isLiked ? 'currentColor' : 'none'}
                        />
                        <span
                          className={`text-[13px] font-semibold ${
                            moment.isLiked ? 'text-[#E8445A]' : 'text-[#9E9E9E]'
                          }`}
                        >
                          {moment.heartCount}
                        </span>
                      </button>

                      {(() => {
                        const comments = moment.comments ?? [];
                        const totalComments =
                          comments.length +
                          comments.reduce(
                            (sum, c) => sum + (c.replies?.length ?? 0),
                            0
                          );
                        const isOpen = Boolean(openCommentsByMoment[moment.id]);
                        return (
                          <button
                            type="button"
                            onClick={() =>
                              setOpenCommentsByMoment((prev) => ({
                                ...prev,
                                [moment.id]: !prev[moment.id],
                              }))
                            }
                            className={`flex items-center gap-1.5 px-2 py-1.5 rounded-lg hover:bg-[#FAFAFA] transition-colors cursor-pointer ${
                              isOpen ? 'text-[#E8445A] font-semibold' : 'text-[#9E9E9E] hover:text-[#6B7280]'
                            }`}
                          >
                            <MessageCircle className="w-[18px] h-[18px]" />
                            <span className="text-[13px]">
                              Reply{totalComments > 0 ? ` (${totalComments})` : ''}
                            </span>
                          </button>
                        );
                      })()}
                    </div>

                    {openCommentsByMoment[moment.id] && (
                      <div className="px-3.5 pb-3.5 pt-2 border-t border-[#F3F4F6] bg-[#FAFAFA]/70 space-y-2.5">
                        {(moment.comments ?? []).length === 0 ? (
                          <p className="text-[12px] text-[#9E9E9E]">
                            No comments yet. Start the conversation below!
                          </p>
                        ) : (
                          <div className="space-y-2.5">
                            {(moment.comments ?? []).map((comment) => {
                              const commentLiked =
                                comment.likedByRoles.includes(activeRole);
                              return (
                                <div key={comment.id} className="space-y-1.5">
                                  <div className="flex items-start gap-2">
                                    <img
                                      src={comment.authorAvatarUrl}
                                      alt={comment.authorName}
                                      className="w-7 h-7 rounded-full object-cover shrink-0 mt-0.5"
                                    />
                                    <div className="flex-1 min-w-0">
                                      <div className="inline-block max-w-full bg-white rounded-2xl px-3 py-2 border border-[#EEEEEE]">
                                        <p className="text-[12px] font-bold text-[#1A1A2E]">
                                          {comment.authorName}
                                        </p>
                                        <p className="text-[12.5px] text-[#374151] leading-snug break-words">
                                          {comment.text}
                                        </p>
                                      </div>
                                      <div className="flex items-center gap-3 px-2 mt-1 text-[11px] font-semibold">
                                        <span className="text-[#9E9E9E] font-normal">
                                          {formatTimeAgo(comment.createdAt)}
                                        </span>
                                        <button
                                          type="button"
                                          onClick={() =>
                                            toggleMomentCommentLike(
                                              moment.id,
                                              comment.id
                                            )
                                          }
                                          className={`inline-flex items-center gap-1 cursor-pointer ${
                                            commentLiked
                                              ? 'text-[#E8445A]'
                                              : 'text-[#6B7280] hover:text-[#1A1A2E]'
                                          }`}
                                        >
                                          <ThumbsUp className="w-3 h-3" />
                                          <span>
                                            Like
                                            {comment.likeCount > 0
                                              ? ` (${comment.likeCount})`
                                              : ''}
                                          </span>
                                        </button>
                                        <button
                                          type="button"
                                          onClick={() => {
                                            setReplyTargetByMoment((prev) => ({
                                              ...prev,
                                              [moment.id]: {
                                                commentId: comment.id,
                                                authorName: comment.authorName,
                                              },
                                            }));
                                            setCommentDraftByMoment((prev) => ({
                                              ...prev,
                                              [moment.id]: `@${comment.authorName} `,
                                            }));
                                          }}
                                          className="text-[#6B7280] hover:text-[#9B59B6] cursor-pointer"
                                        >
                                          Reply
                                        </button>
                                      </div>

                                      {/* Nested Replies (Facebook-style) */}
                                      {(comment.replies ?? []).length > 0 && (
                                        <div className="mt-2 pl-3 border-l-2 border-[#E5E7EB] space-y-2">
                                          {(comment.replies ?? []).map((reply) => {
                                            const replyLiked =
                                              reply.likedByRoles.includes(activeRole);
                                            return (
                                              <div
                                                key={reply.id}
                                                className="flex items-start gap-2"
                                              >
                                                <img
                                                  src={reply.authorAvatarUrl}
                                                  alt={reply.authorName}
                                                  className="w-6 h-6 rounded-full object-cover shrink-0 mt-0.5"
                                                />
                                                <div className="flex-1 min-w-0">
                                                  <div className="inline-block max-w-full bg-white rounded-2xl px-2.5 py-1.5 border border-[#EEEEEE]">
                                                    <p className="text-[11.5px] font-bold text-[#1A1A2E]">
                                                      {reply.authorName}
                                                    </p>
                                                    <p className="text-[12px] text-[#374151] leading-snug break-words">
                                                      {reply.text}
                                                    </p>
                                                  </div>
                                                  <div className="flex items-center gap-3 px-2 mt-0.5 text-[10.5px] font-semibold">
                                                    <span className="text-[#9E9E9E] font-normal">
                                                      {formatTimeAgo(reply.createdAt)}
                                                    </span>
                                                    <button
                                                      type="button"
                                                      onClick={() =>
                                                        toggleMomentCommentLike(
                                                          moment.id,
                                                          comment.id,
                                                          reply.id
                                                        )
                                                      }
                                                      className={`inline-flex items-center gap-1 cursor-pointer ${
                                                        replyLiked
                                                          ? 'text-[#E8445A]'
                                                          : 'text-[#6B7280] hover:text-[#1A1A2E]'
                                                      }`}
                                                    >
                                                      <ThumbsUp className="w-2.5 h-2.5" />
                                                      <span>
                                                        Like
                                                        {reply.likeCount > 0
                                                          ? ` (${reply.likeCount})`
                                                          : ''}
                                                      </span>
                                                    </button>
                                                    <button
                                                      type="button"
                                                      onClick={() => {
                                                        setReplyTargetByMoment((prev) => ({
                                                          ...prev,
                                                          [moment.id]: {
                                                            commentId: comment.id,
                                                            authorName: reply.authorName,
                                                          },
                                                        }));
                                                        setCommentDraftByMoment((prev) => ({
                                                          ...prev,
                                                          [moment.id]: `@${reply.authorName} `,
                                                        }));
                                                      }}
                                                      className="text-[#6B7280] hover:text-[#9B59B6] cursor-pointer"
                                                    >
                                                      Reply
                                                    </button>
                                                  </div>
                                                </div>
                                              </div>
                                            );
                                          })}
                                        </div>
                                      )}
                                    </div>
                                  </div>
                                </div>
                              );
                            })}
                          </div>
                        )}

                        {replyTargetByMoment[moment.id] && (
                          <div className="flex items-center justify-between text-[11px] px-2.5 py-1 rounded-lg bg-[#9B59B6]/10 text-[#9B59B6]">
                            <span>
                              Replying to{' '}
                              <strong>
                                {replyTargetByMoment[moment.id]?.authorName}
                              </strong>
                            </span>
                            <button
                              type="button"
                              onClick={() =>
                                setReplyTargetByMoment((prev) => ({
                                  ...prev,
                                  [moment.id]: null,
                                }))
                              }
                              className="font-semibold hover:underline cursor-pointer"
                            >
                              Cancel
                            </button>
                          </div>
                        )}

                        <form
                          onSubmit={(e) => {
                            e.preventDefault();
                            const draft = commentDraftByMoment[moment.id] ?? '';
                            if (!draft.trim()) return;
                            const target = replyTargetByMoment[moment.id];
                            addMomentComment(
                              moment.id,
                              draft,
                              target?.commentId
                            );
                            setCommentDraftByMoment((prev) => ({
                              ...prev,
                              [moment.id]: '',
                            }));
                            setReplyTargetByMoment((prev) => ({
                              ...prev,
                              [moment.id]: null,
                            }));
                          }}
                          className="flex items-center gap-2 pt-1"
                        >
                          <input
                            type="text"
                            value={commentDraftByMoment[moment.id] ?? ''}
                            onChange={(e) =>
                              setCommentDraftByMoment((prev) => ({
                                ...prev,
                                [moment.id]: e.target.value,
                              }))
                            }
                            placeholder={
                              replyTargetByMoment[moment.id]
                                ? `Reply to ${replyTargetByMoment[moment.id]?.authorName}...`
                                : 'Write a comment...'
                            }
                            className="flex-1 px-3 py-2 rounded-full bg-white border border-[#E5E7EB] text-[12.5px] focus:outline-none focus:border-[#E8445A]"
                          />
                          <button
                            type="submit"
                            aria-label="Post comment"
                            className="w-8 h-8 rounded-full bg-[#E8445A] text-white flex items-center justify-center shrink-0 hover:bg-[#d6384d] cursor-pointer"
                          >
                            <Send className="w-3.5 h-3.5" />
                          </button>
                        </form>
                      </div>
                    )}
                  </article>
                );
              })}
            </div>
          )}
        </section>
      </main>

      {/* Heart Confirmation Floating Banner */}
      {showHeartBanner && (
        <div className="fixed left-4 right-4 md:left-auto md:right-24 bottom-[152px] md:bottom-24 z-40 flex justify-center md:justify-end pointer-events-none">
          <div className="bg-[#E8445A] text-white px-4 py-3 rounded-2xl shadow-[0_6px_16px_rgba(232,68,90,0.3)] flex items-center gap-2.5 text-[13px] font-semibold">
            <Heart className="w-[18px] h-[18px] shrink-0" fill="currentColor" />
            <span>
              💌 Heart Count {dailyHeartCount} times sent to {partnerFirstName}!
            </span>
          </div>
        </div>
      )}

      {/* Pulsing Heart FAB */}
      <div className="fixed right-5 bottom-[84px] md:bottom-8 z-30 w-14 h-14 flex items-center justify-center">
        {heartWaveKey > 0 && (
          <React.Fragment key={heartWaveKey}>
            <span className="absolute inset-0 rounded-full bg-[#E8445A] animate-heart-wave-1 pointer-events-none" />
            <span className="absolute inset-0 rounded-full bg-[#E8445A] animate-heart-wave-2 pointer-events-none" />
          </React.Fragment>
        )}
        <button
          type="button"
          onClick={handleHeartFabTap}
          aria-label="Send Heart Pulse"
          className="relative w-14 h-14 rounded-full bg-gradient-to-br from-[#E8445A] to-[#C0392B] text-white shadow-[0_6px_16px_rgba(232,68,90,0.4)] flex items-center justify-center active:scale-90 transition-transform cursor-pointer"
        >
          <Heart className="w-6 h-6" fill="currentColor" />
        </button>
      </div>

      {showAddMoment && <AddMomentModal onClose={() => setShowAddMoment(false)} />}
    </div>
  );
};
