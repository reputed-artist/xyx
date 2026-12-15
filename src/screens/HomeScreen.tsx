import React, { useEffect, useRef, useState } from 'react';
import {
  Bell,
  CheckCircle2,
  ChevronLeft,
  ChevronRight,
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
  Pencil,
  Play,
  Send,
  ShieldCheck,
  Sparkles,
  ThumbsUp,
  Trash2,
  Utensils,
  Volume2,
  VolumeX,
  X,
  XCircle,
} from 'lucide-react';
import { useApp } from '../context/AppContext';
import { Moment, PlanItem } from '../types';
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

const MomentImageCarousel: React.FC<{
  urls: string[];
  altBase: string;
  onImageClick: (index: number) => void;
}> = ({ urls, altBase, onImageClick }) => {
  const scrollerRef = useRef<HTMLDivElement>(null);
  const [activeIdx, setActiveIdx] = useState(0);

  const scrollToIdx = (nextIdx: number) => {
    const el = scrollerRef.current;
    if (!el) return;
    const clamped = Math.max(0, Math.min(urls.length - 1, nextIdx));
    el.scrollTo({ left: clamped * el.clientWidth, behavior: 'smooth' });
    setActiveIdx(clamped);
  };

  const handleScroll = () => {
    const el = scrollerRef.current;
    if (!el || el.clientWidth === 0) return;
    const idx = Math.round(el.scrollLeft / el.clientWidth);
    if (idx !== activeIdx) setActiveIdx(idx);
  };

  return (
    <div className="relative w-full aspect-square group">
      <div
        ref={scrollerRef}
        onScroll={handleScroll}
        className="w-full h-full flex overflow-x-auto snap-x snap-mandatory no-scrollbar scroll-smooth"
      >
        {urls.map((url, imgIdx) => (
          <img
            key={`${altBase}-${imgIdx}`}
            src={url}
            alt={`${altBase} ${imgIdx + 1}`}
            onClick={() => onImageClick(imgIdx)}
            className="w-full h-full shrink-0 snap-center object-cover cursor-pointer"
          />
        ))}
      </div>

      <div className="absolute top-2.5 right-3 px-2.5 py-0.5 rounded-full bg-black/60 text-white text-[11px] font-semibold pointer-events-none">
        {activeIdx + 1} / {urls.length}
      </div>

      {activeIdx > 0 && (
        <button
          type="button"
          onClick={() => scrollToIdx(activeIdx - 1)}
          aria-label="Previous photo"
          className="absolute left-2 top-1/2 -translate-y-1/2 w-7 h-7 rounded-full bg-black/45 text-white flex items-center justify-center hover:bg-black/65 cursor-pointer"
        >
          <ChevronLeft className="w-4 h-4" />
        </button>
      )}

      {activeIdx < urls.length - 1 && (
        <button
          type="button"
          onClick={() => scrollToIdx(activeIdx + 1)}
          aria-label="Next photo"
          className="absolute right-2 top-1/2 -translate-y-1/2 w-7 h-7 rounded-full bg-black/45 text-white flex items-center justify-center hover:bg-black/65 cursor-pointer"
        >
          <ChevronRight className="w-4 h-4" />
        </button>
      )}

      <div className="absolute bottom-2.5 inset-x-0 flex items-center justify-center gap-1.5 pointer-events-none">
        {urls.map((_, idx) => (
          <span
            key={idx}
            className={`rounded-full transition-all ${
              idx === activeIdx
                ? 'w-2 h-2 bg-white'
                : 'w-1.5 h-1.5 bg-white/55'
            }`}
          />
        ))}
      </div>
    </div>
  );
};

const MomentSinglePhoto: React.FC<{
  src: string;
  alt: string;
  onClick: () => void;
}> = ({ src, alt, onClick }) => {
  const [aspectRatio, setAspectRatio] = useState<number>(4 / 3);

  return (
    <div
      onClick={onClick}
      style={{ aspectRatio }}
      className="w-full overflow-hidden bg-black/5 cursor-pointer"
    >
      <img
        src={src}
        alt={alt}
        onLoad={(e) => {
          const img = e.currentTarget;
          if (img.naturalWidth > 0 && img.naturalHeight > 0) {
            const raw = img.naturalWidth / img.naturalHeight;
            setAspectRatio(Math.max(0.8, Math.min(1.91, raw)));
          }
        }}
        className="w-full h-full object-cover"
      />
    </div>
  );
};

const MomentVideoPlayer: React.FC<{
  src: string;
  onExpand: () => void;
}> = ({ src, onExpand }) => {
  const containerRef = useRef<HTMLDivElement>(null);
  const videoRef = useRef<HTMLVideoElement>(null);
  const [isMuted, setIsMuted] = useState(true);
  const [isPlaying, setIsPlaying] = useState(false);
  const [aspectRatio, setAspectRatio] = useState<number>(4 / 3);

  useEffect(() => {
    const el = containerRef.current;
    const video = videoRef.current;
    if (!el || !video) return;

    const observer = new IntersectionObserver(
      (entries) => {
        const entry = entries[0];
        if (!entry) return;
        if (entry.isIntersecting && entry.intersectionRatio >= 0.55) {
          video.play().catch(() => {
            // Browser may block unmuted autoplay; ensure muted fallback
            video.muted = true;
            setIsMuted(true);
            video.play().catch(() => {});
          });
        } else {
          video.pause();
        }
      },
      { threshold: [0, 0.35, 0.55, 0.85] }
    );

    observer.observe(el);
    return () => observer.disconnect();
  }, [src]);

  return (
    <div
      ref={containerRef}
      onClick={() => {
        videoRef.current?.pause();
        onExpand();
      }}
      style={{ aspectRatio }}
      className="relative w-full bg-black cursor-pointer group overflow-hidden"
    >
      <video
        ref={videoRef}
        src={src}
        muted={isMuted}
        loop
        playsInline
        preload="metadata"
        onLoadedMetadata={(e) => {
          const v = e.currentTarget;
          if (v.videoWidth > 0 && v.videoHeight > 0) {
            const raw = v.videoWidth / v.videoHeight;
            setAspectRatio(Math.max(0.8, Math.min(1.91, raw)));
          }
        }}
        onPlay={() => setIsPlaying(true)}
        onPause={() => setIsPlaying(false)}
        className="w-full h-full object-cover bg-black"
      />
      {!isPlaying && (
        <div className="absolute inset-0 flex items-center justify-center pointer-events-none">
          <div className="w-12 h-12 rounded-full bg-black/55 text-white flex items-center justify-center">
            <Play className="w-6 h-6 ml-0.5" fill="currentColor" />
          </div>
        </div>
      )}
      <button
        type="button"
        onClick={(e) => {
          e.stopPropagation();
          const video = videoRef.current;
          const next = !isMuted;
          setIsMuted(next);
          if (video) {
            video.muted = next;
            if (!next && video.paused) {
              video.play().catch(() => {});
            }
          }
        }}
        aria-label={isMuted ? 'Unmute video' : 'Mute video'}
        className="absolute bottom-2.5 right-3 w-8 h-8 rounded-full bg-black/60 hover:bg-black/80 text-white flex items-center justify-center cursor-pointer"
      >
        {isMuted ? (
          <VolumeX className="w-4 h-4" />
        ) : (
          <Volume2 className="w-4 h-4" />
        )}
      </button>
    </div>
  );
};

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
    deleteMoment,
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
  const [editingMoment, setEditingMoment] = useState<Moment | null>(null);
  const [deletingMoment, setDeletingMoment] = useState<Moment | null>(null);
  const [openMenuMomentId, setOpenMenuMomentId] = useState<string | null>(null);
  const [lightbox, setLightbox] = useState<{
    type?: 'image' | 'video';
    urls: string[];
    index: number;
    caption?: string;
  } | null>(null);
  const lightboxScrollerRef = useRef<HTMLDivElement>(null);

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

  useEffect(() => {
    if (!openMenuMomentId) return;
    const handleOutsideClick = (e: MouseEvent) => {
      const target = e.target as HTMLElement | null;
      if (!target?.closest('[data-moment-menu]')) {
        setOpenMenuMomentId(null);
      }
    };
    document.addEventListener('mousedown', handleOutsideClick);
    return () => document.removeEventListener('mousedown', handleOutsideClick);
  }, [openMenuMomentId]);

  useEffect(() => {
    if (!lightbox) return;
    const scroller = lightboxScrollerRef.current;
    if (scroller) {
      scroller.scrollTo({
        left: lightbox.index * scroller.clientWidth,
        behavior: 'auto',
      });
    }
    const handleKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape') {
        setLightbox(null);
      } else if (e.key === 'ArrowLeft') {
        setLightbox((prev) => {
          if (!prev || prev.index <= 0) return prev;
          const nextIdx = prev.index - 1;
          const el = lightboxScrollerRef.current;
          if (el) el.scrollTo({ left: nextIdx * el.clientWidth, behavior: 'smooth' });
          return { ...prev, index: nextIdx };
        });
      } else if (e.key === 'ArrowRight') {
        setLightbox((prev) => {
          if (!prev || prev.index >= prev.urls.length - 1) return prev;
          const nextIdx = prev.index + 1;
          const el = lightboxScrollerRef.current;
          if (el) el.scrollTo({ left: nextIdx * el.clientWidth, behavior: 'smooth' });
          return { ...prev, index: nextIdx };
        });
      }
    };
    window.addEventListener('keydown', handleKey);
    return () => window.removeEventListener('keydown', handleKey);
  }, [lightbox?.urls]);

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
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4 items-start">
              {moments.map((moment) => {
                const isYou = moment.userId === user.id || moment.authorName === 'You';
                const canVerifyProof =
                  moment.proofStatus === 'pending_verification' &&
                  moment.proofSubmittedBy !== activeRole;
                const hasText = Boolean(moment.text && moment.text.trim().length > 0);

                return (
                  <article
                    key={moment.id}
                    style={{ borderLeftColor: isYou ? '#9B59B6' : '#E8445A' }}
                    className="bg-white rounded-2xl border-l-[3px] shadow-[0_4px_12px_rgba(0,0,0,0.06)] flex flex-col"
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
                      <div className="relative" data-moment-menu>
                        <button
                          type="button"
                          onClick={() =>
                            setOpenMenuMomentId((cur) =>
                              cur === moment.id ? null : moment.id
                            )
                          }
                          aria-label="More options"
                          className="w-8 h-8 rounded-full flex items-center justify-center text-[#9E9E9E] hover:bg-[#FAFAFA] cursor-pointer"
                        >
                          <MoreHorizontal className="w-4 h-4" />
                        </button>
                        {openMenuMomentId === moment.id && (
                          <div className="absolute right-0 top-9 z-30 w-36 bg-white rounded-xl shadow-lg border border-[#F0F0F0] py-1.5 overflow-hidden">
                            <button
                              type="button"
                              onClick={() => {
                                setOpenMenuMomentId(null);
                                setEditingMoment(moment);
                              }}
                              className="w-full px-3.5 py-2 text-left text-[13px] font-medium text-[#1A1A2E] hover:bg-[#FAFAFA] flex items-center gap-2.5 cursor-pointer"
                            >
                              <Pencil className="w-3.5 h-3.5 text-[#6B7280]" />
                              <span>Edit</span>
                            </button>
                            <button
                              type="button"
                              onClick={() => {
                                setOpenMenuMomentId(null);
                                setDeletingMoment(moment);
                              }}
                              className="w-full px-3.5 py-2 text-left text-[13px] font-medium text-[#E74C3C] hover:bg-[#FFF5F6] flex items-center gap-2.5 cursor-pointer"
                            >
                              <Trash2 className="w-3.5 h-3.5" />
                              <span>Delete</span>
                            </button>
                          </div>
                        )}
                      </div>
                    </div>

                    {moment.videoUrl ? (
                      <MomentVideoPlayer
                        src={moment.videoUrl}
                        onExpand={() =>
                          setLightbox({
                            type: 'video',
                            urls: [moment.videoUrl!],
                            index: 0,
                            caption: moment.text,
                          })
                        }
                      />
                    ) : moment.imageUrls && moment.imageUrls.length > 1 ? (
                      <MomentImageCarousel
                        urls={moment.imageUrls}
                        altBase={moment.text || 'Shared moment'}
                        onImageClick={(idx) =>
                          setLightbox({
                            type: 'image',
                            urls: moment.imageUrls!,
                            index: idx,
                            caption: moment.text,
                          })
                        }
                      />
                    ) : moment.imageUrl ? (
                      <MomentSinglePhoto
                        src={moment.imageUrl}
                        alt={moment.text || 'Shared moment'}
                        onClick={() =>
                          setLightbox({
                            type: 'image',
                            urls: [moment.imageUrl!],
                            index: 0,
                            caption: moment.text,
                          })
                        }
                      />
                    ) : moment.videoName ? (
                      <div className="mx-3.5 my-1 p-3 rounded-xl bg-[#9B59B6]/10 text-[#9B59B6] text-[12px] font-medium">
                        🎬 Video clip: {moment.videoName}
                      </div>
                    ) : null}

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

                    {hasText && (
                      <p className="px-3.5 pt-3 text-[13px] text-[#1A1A2E] leading-relaxed">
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

      {editingMoment && (
        <AddMomentModal
          initialMoment={editingMoment}
          onClose={() => setEditingMoment(null)}
        />
      )}

      {deletingMoment && (
        <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/50 backdrop-blur-[2px]">
          <div className="w-full max-w-sm bg-white rounded-[24px] p-6 shadow-2xl space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-[18px] font-bold text-[#1A1A2E]">
                Delete moment?
              </h3>
              <button
                type="button"
                onClick={() => setDeletingMoment(null)}
                className="w-8 h-8 rounded-full bg-[#F5F5F5] flex items-center justify-center text-[#6B7280] hover:bg-[#EAEAEA] cursor-pointer"
              >
                <X className="w-4 h-4" />
              </button>
            </div>
            <p className="text-[13px] text-[#6B7280] leading-relaxed">
              This moment will be permanently removed from your timeline.
            </p>
            <div className="flex items-center gap-2.5 pt-1">
              <button
                type="button"
                onClick={() => setDeletingMoment(null)}
                className="flex-1 py-2.5 rounded-xl border border-[#E5E7EB] text-[13.5px] font-semibold text-[#1A1A2E] hover:bg-[#FAFAFA] cursor-pointer"
              >
                Cancel
              </button>
              <button
                type="button"
                onClick={() => {
                  deleteMoment(deletingMoment.id);
                  setDeletingMoment(null);
                }}
                className="flex-1 py-2.5 rounded-xl bg-[#E74C3C] hover:bg-[#d43b2c] text-[13.5px] font-semibold text-white cursor-pointer"
              >
                Delete
              </button>
            </div>
          </div>
        </div>
      )}

      {lightbox && (
        <div
          onClick={() => setLightbox(null)}
          className="fixed inset-0 z-50 bg-black/95 flex flex-col justify-between select-none"
        >
          <div
            onClick={(e) => e.stopPropagation()}
            className="flex items-center justify-between px-4 py-3 text-white z-10"
          >
            <div className="text-[13px] font-semibold px-3 py-1 rounded-full bg-white/15">
              {lightbox.type === 'video'
                ? 'Video'
                : lightbox.urls.length > 1
                ? `${lightbox.index + 1} / ${lightbox.urls.length}`
                : 'Photo'}
            </div>
            <button
              type="button"
              onClick={() => setLightbox(null)}
              aria-label="Close full image"
              className="w-10 h-10 rounded-full bg-white/15 hover:bg-white/25 text-white flex items-center justify-center cursor-pointer"
            >
              <X className="w-5 h-5" />
            </button>
          </div>

          <div
            onClick={(e) => e.stopPropagation()}
            className="relative flex-1 flex items-center justify-center overflow-hidden"
          >
            {lightbox.type === 'video' ? (
              <div
                onClick={() => setLightbox(null)}
                className="w-full h-full flex items-center justify-center p-4"
              >
                <video
                  src={lightbox.urls[0]}
                  controls
                  autoPlay
                  playsInline
                  onClick={(e) => e.stopPropagation()}
                  className="max-w-full max-h-[82vh] rounded-lg shadow-2xl bg-black"
                />
              </div>
            ) : (
              <div
                ref={lightboxScrollerRef}
                onScroll={() => {
                  const el = lightboxScrollerRef.current;
                  if (!el || el.clientWidth === 0) return;
                  const idx = Math.round(el.scrollLeft / el.clientWidth);
                  setLightbox((prev) =>
                    prev && prev.index !== idx ? { ...prev, index: idx } : prev
                  );
                }}
                className="w-full h-full flex overflow-x-auto snap-x snap-mandatory no-scrollbar scroll-smooth items-center"
              >
                {lightbox.urls.map((url, idx) => (
                  <div
                    key={`lb-${idx}`}
                    onClick={() => setLightbox(null)}
                    className="w-full h-full shrink-0 snap-center flex items-center justify-center p-4"
                  >
                    <img
                      src={url}
                      alt={`Expanded moment ${idx + 1}`}
                      onClick={(e) => e.stopPropagation()}
                      className="max-w-full max-h-[82vh] object-contain rounded-lg shadow-2xl"
                    />
                  </div>
                ))}
              </div>
            )}

            {lightbox.urls.length > 1 && lightbox.index > 0 && (
              <button
                type="button"
                onClick={() => {
                  const nextIdx = lightbox.index - 1;
                  const el = lightboxScrollerRef.current;
                  if (el) el.scrollTo({ left: nextIdx * el.clientWidth, behavior: 'smooth' });
                  setLightbox((prev) => (prev ? { ...prev, index: nextIdx } : prev));
                }}
                aria-label="Previous photo"
                className="absolute left-3 sm:left-6 top-1/2 -translate-y-1/2 w-10 h-10 rounded-full bg-white/15 hover:bg-white/30 text-white flex items-center justify-center cursor-pointer"
              >
                <ChevronLeft className="w-6 h-6" />
              </button>
            )}

            {lightbox.urls.length > 1 && lightbox.index < lightbox.urls.length - 1 && (
              <button
                type="button"
                onClick={() => {
                  const nextIdx = lightbox.index + 1;
                  const el = lightboxScrollerRef.current;
                  if (el) el.scrollTo({ left: nextIdx * el.clientWidth, behavior: 'smooth' });
                  setLightbox((prev) => (prev ? { ...prev, index: nextIdx } : prev));
                }}
                aria-label="Next photo"
                className="absolute right-3 sm:right-6 top-1/2 -translate-y-1/2 w-10 h-10 rounded-full bg-white/15 hover:bg-white/30 text-white flex items-center justify-center cursor-pointer"
              >
                <ChevronRight className="w-6 h-6" />
              </button>
            )}
          </div>

          <div
            onClick={(e) => e.stopPropagation()}
            className="px-6 py-4 text-center space-y-2.5"
          >
            {lightbox.urls.length > 1 && (
              <div className="flex items-center justify-center gap-1.5">
                {lightbox.urls.map((_, idx) => (
                  <span
                    key={idx}
                    className={`rounded-full transition-all ${
                      idx === lightbox.index
                        ? 'w-2.5 h-2.5 bg-white'
                        : 'w-1.5 h-1.5 bg-white/45'
                    }`}
                  />
                ))}
              </div>
            )}
            {lightbox.caption && (
              <p className="text-[13px] text-white/90 max-w-2xl mx-auto line-clamp-2">
                {lightbox.caption}
              </p>
            )}
          </div>
        </div>
      )}
    </div>
  );
};
