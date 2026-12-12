import React, { useState } from 'react';
import {
  ArrowLeft,
  Calendar,
  Camera,
  CheckCircle2,
  ChevronRight,
  Clock,
  Coffee,
  Compass,
  Eye,
  Film,
  Flame,
  Footprints,
  Gift,
  Globe,
  Lock,
  MapPin,
  MessageSquare,
  Moon,
  Paintbrush,
  Plus,
  Puzzle,
  RefreshCw,
  Repeat,
  Send,
  ShieldCheck,
  Sun,
  Target,
  Trophy,
  Utensils,
  X,
  XCircle,
} from 'lucide-react';
import { PlansSubTab, useApp } from '../context/AppContext';
import {
  ChallengeItem,
  ChallengeSuggestion,
  LifeGoalItem,
  PlanItem,
  ProofStatus,
} from '../types';
import { StatusBadge } from '../components/StatusBadge';
import { SubmitProofModal } from '../components/SubmitProofModal';

function PlanItemIcon({ name, color }: { name: PlanItem['iconName']; color: string }) {
  const props = { className: 'w-5 h-5', style: { color } };
  switch (name) {
    case 'walk':
      return <Footprints {...props} />;
    case 'dinner':
      return <Utensils {...props} />;
    case 'movie':
      return <Film {...props} />;
    case 'hike':
      return <Compass {...props} />;
    case 'stars':
      return <Moon {...props} />;
    case 'coffee':
      return <Coffee {...props} />;
    case 'sun':
      return <Sun {...props} />;
    case 'brush':
      return <Paintbrush {...props} />;
    case 'puzzle':
      return <Puzzle {...props} />;
    default:
      return <Calendar {...props} />;
  }
}

export const TodaysPlansScreen: React.FC = () => {
  const {
    plansSubTab,
    setPlansSubTab,
    activeRole,
    switchActiveRole,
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
    moments,
    verifyProofMoment,
    navigate,
  } = useApp();

  const [schedulingSuggestion, setSchedulingSuggestion] = useState<PlanItem | null>(null);
  const [sugDate, setSugDate] = useState(() => new Date().toISOString().slice(0, 10));
  const [sugTime, setSugTime] = useState('19:00');
  const [sugNote, setSugNote] = useState('');
  const [activePlan, setActivePlan] = useState<PlanItem | null>(null);
  const [showReasonInput, setShowReasonInput] = useState(false);
  const [reasonText, setReasonText] = useState('');
  const [showReschedule, setShowReschedule] = useState(false);
  const [newDate, setNewDate] = useState(() => new Date().toISOString().slice(0, 10));
  const [newTime, setNewTime] = useState('19:30');

  // Create Plan / Request Modal
  const [showCreatePlanModal, setShowCreatePlanModal] = useState(false);
  const [planMode, setPlanMode] = useState<'request' | 'direct'>('request');
  const [createTitle, setCreateTitle] = useState('');
  const [createDesc, setCreateDesc] = useState('');
  const [createDate, setCreateDate] = useState(() => new Date().toISOString().slice(0, 10));
  const [createTime, setCreateTime] = useState('18:00');

  // Reject Reason State (for Plan Requests & Challenges)
  const [rejectingItem, setRejectingItem] = useState<{
    kind: 'plan' | 'challenge';
    id: string;
  } | null>(null);
  const [rejectReasonText, setRejectReasonText] = useState('');

  // Create Challenge Modal
  const [showCreateChallengeModal, setShowCreateChallengeModal] = useState(false);
  const [chTitle, setChTitle] = useState('');
  const [chDesc, setChDesc] = useState('');
  const [chDate, setChDate] = useState(() => new Date().toISOString().slice(0, 10));
  const [chTime, setChTime] = useState('20:00');
  const [chStake, setChStake] = useState('');

  // Create Life Goal Modal
  const [showCreateGoalModal, setShowCreateGoalModal] = useState(false);
  const [goalTitle, setGoalTitle] = useState('');
  const [goalCategory, setGoalCategory] = useState<LifeGoalItem['category']>('Travel');
  const [goalTargetDate, setGoalTargetDate] = useState('');
  const [goalDesc, setGoalDesc] = useState('');
  const [goalVisibility, setGoalVisibility] = useState<'open' | 'surprise'>('open');

  // Proof Submission Modal
  const [proofTarget, setProofTarget] = useState<{
    linkedType: 'plan' | 'challenge' | 'goal';
    linkedId: string;
    linkedTitle: string;
  } | null>(null);

  // Proof Inspection / Completion Check Modal
  const [inspectingTarget, setInspectingTarget] = useState<{
    linkedType: 'plan' | 'challenge' | 'goal';
    linkedId: string;
    linkedTitle: string;
    proofStatus?: ProofStatus;
    proofMomentId?: string;
    isSelfMarkedDone?: boolean;
  } | null>(null);
  const [inspectRejectMode, setInspectRejectMode] = useState(false);
  const [inspectRejectReason, setInspectRejectReason] = useState('');

  const scheduledPlans = plans.filter((p) => !p.isRequest);
  const scheduledChallenges = challenges.filter(
    (c) => c.status === 'accepted' || c.status === 'proof_submitted' || c.status === 'completed'
  );
  const planRequests = plans.filter((p) => p.isRequest);
  const pendingReqCount = planRequests.filter((p) => p.requestStatus === 'pending').length;

  const findProofMoment = (
    linkedType: 'plan' | 'challenge' | 'goal',
    linkedId: string,
    proofMomentId?: string
  ) =>
    moments.find(
      (m) =>
        (proofMomentId && m.id === proofMomentId) ||
        (m.linkedType === linkedType && m.linkedId === linkedId)
    );

  const handlePlanFormSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!createTitle.trim()) return;
    const timeLabel = `${createDate} • ${createTime}`;
    if (planMode === 'request') {
      requestPlanSchedule({
        title: createTitle.trim(),
        time: timeLabel,
        description: createDesc.trim(),
      });
      setPlansSubTab('requests');
    } else {
      addPlan({
        title: createTitle.trim(),
        time: timeLabel,
        description: createDesc.trim() || 'Created from your plan request.',
        details: 'Created plan details. Update it later from your schedule.',
        iconName: 'event',
        color: '#E8445A',
        status: 'pending',
        statusLabel: 'Planned',
        isRequest: false,
        proofStatus: 'none',
      });
      setPlansSubTab('scheduled');
    }
    setCreateTitle('');
    setCreateDesc('');
    setShowCreatePlanModal(false);
  };

  const handleChallengeSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!chTitle.trim()) return;
    createChallenge({
      title: chTitle.trim(),
      description: chDesc.trim() || 'Complete this challenge together!',
      scheduledTime: `${chDate} • ${chTime}`,
      rewardOrStake: chStake.trim(),
    });
    setChTitle('');
    setChDesc('');
    setChStake('');
    setShowCreateChallengeModal(false);
    setPlansSubTab('challenges');
  };

  const handleGoalSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!goalTitle.trim()) return;
    createLifeGoal({
      title: goalTitle.trim(),
      category: goalCategory,
      targetDate: goalTargetDate.trim() || '2027',
      description: goalDesc.trim(),
      visibility: goalVisibility,
    });
    setGoalTitle('');
    setGoalTargetDate('');
    setGoalDesc('');
    setGoalVisibility('open');
    setShowCreateGoalModal(false);
    setPlansSubTab('goals');
  };

  const handleScheduleSuggestedChallenge = (item: ChallengeSuggestion) => {
    setChTitle(item.title);
    setChDesc(item.details);
    setChStake(item.rewardOrStake);
    setShowCreateChallengeModal(true);
  };

  const handleAddSuggestion = (sug: PlanItem) => {
    setSchedulingSuggestion(sug);
    setSugDate(new Date().toISOString().slice(0, 10));
    setSugTime('19:00');
    setSugNote('');
  };

  const handleRequestSuggestionSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!schedulingSuggestion) return;
    const formattedTime = `${sugDate} • ${sugTime}`;
    requestPlanSchedule({
      title: schedulingSuggestion.title,
      time: formattedTime,
      description: sugNote.trim() || schedulingSuggestion.description,
      details: schedulingSuggestion.details,
      iconName: schedulingSuggestion.iconName,
      color: schedulingSuggestion.color,
    });
    setSchedulingSuggestion(null);
    setSugNote('');
    setPlansSubTab('requests');
  };

  const openActionSheet = (plan: PlanItem) => {
    setActivePlan(plan);
    setShowReasonInput(false);
    setShowReschedule(false);
    setReasonText('');
  };

  const handleHeaderPlus = () => {
    if (plansSubTab === 'challenges') {
      setShowCreateChallengeModal(true);
    } else if (plansSubTab === 'goals') {
      setShowCreateGoalModal(true);
    } else {
      setPlanMode(plansSubTab === 'requests' ? 'request' : 'request');
      setShowCreatePlanModal(true);
    }
  };

  const tabs: { id: PlansSubTab; label: string; count?: number }[] = [
    { id: 'scheduled', label: 'Scheduled' },
    { id: 'requests', label: 'Requests', count: pendingReqCount },
    { id: 'challenges', label: 'Challenges' },
    { id: 'goals', label: 'Life Goals' },
    { id: 'suggestions', label: 'Suggestions' },
  ];

  const partnerLabel = (role?: 'male' | 'female') =>
    role === 'female' ? 'Priya (Female)' : 'Arjun (Male)';

  return (
    <div className="min-h-screen bg-[#FDF8F8] pb-28 md:pb-12 md:pl-22">
      {/* Top Bar */}
      <header className="sticky top-0 z-20 bg-white border-b border-[#F0F0F0]">
        <div className="max-w-3xl mx-auto h-14 px-4 flex items-center justify-between">
          <button
            type="button"
            onClick={() => navigate('home')}
            className="w-9 h-9 rounded-full flex items-center justify-center text-[#1A1A2E] hover:bg-[#F5F5F5] cursor-pointer"
          >
            <ArrowLeft className="w-5 h-5" />
          </button>
          <h1 className="text-[18px] font-bold text-[#1A1A2E]">
            {plansSubTab === 'challenges'
              ? 'Challenges'
              : plansSubTab === 'goals'
              ? 'Life Goals'
              : "Today's Plans"}
          </h1>
          {plansSubTab !== 'suggestions' ? (
            <button
              type="button"
              onClick={handleHeaderPlus}
              aria-label="Create new item"
              className="w-9 h-9 rounded-full flex items-center justify-center text-[#E8445A] hover:bg-[#FFF5F6] cursor-pointer"
            >
              <Plus className="w-5 h-5" />
            </button>
          ) : (
            <div className="w-9" />
          )}
        </div>
      </header>

      <main className="max-w-3xl mx-auto px-4 pt-3">
        {/* Partner Perspective Switcher (for testing Male/Female requests & verification) */}
        <div className="flex items-center justify-between bg-white rounded-xl px-3 py-2 mb-3 border border-[#F0F0F0]">
          <span className="text-[11px] font-semibold text-[#6B7280]">
            Acting as:
          </span>
          <div className="flex items-center gap-1.5">
            <button
              type="button"
              onClick={() => switchActiveRole('male')}
              className={`px-2.5 py-1 rounded-lg text-[11px] font-semibold transition-colors cursor-pointer ${
                activeRole === 'male'
                  ? 'bg-[#9B59B6] text-white'
                  : 'bg-[#F5F5F5] text-[#6B7280]'
              }`}
            >
              Arjun (Male)
            </button>
            <button
              type="button"
              onClick={() => switchActiveRole('female')}
              className={`px-2.5 py-1 rounded-lg text-[11px] font-semibold transition-colors cursor-pointer ${
                activeRole === 'female'
                  ? 'bg-[#E8445A] text-white'
                  : 'bg-[#F5F5F5] text-[#6B7280]'
              }`}
            >
              Priya (Female)
            </button>
          </div>
        </div>

        {/* Segment Controls */}
        <div className="flex items-center gap-2 overflow-x-auto no-scrollbar pb-1 mb-3">
          {tabs.map((tab) => {
            const selected = plansSubTab === tab.id;
            return (
              <button
                key={tab.id}
                type="button"
                onClick={() => setPlansSubTab(tab.id)}
                className={`shrink-0 px-3.5 py-2.5 rounded-[14px] text-[12px] font-bold border transition-colors cursor-pointer flex items-center gap-1.5 ${
                  selected
                    ? 'bg-[#E8445A]/[0.08] border-[#E8445A] text-[#E8445A]'
                    : 'bg-white border-[#FFF5F6] text-[#1A1A2E]'
                }`}
              >
                <span>{tab.label}</span>
                {tab.count !== undefined && tab.count > 0 && (
                  <span className="px-1.5 py-0.2 rounded-full bg-[#E8445A] text-white text-[10px]">
                    {tab.count}
                  </span>
                )}
              </button>
            );
          })}
          {plansSubTab === 'suggestions' && (
            <button
              type="button"
              onClick={() => {
                shuffleSuggestions();
              }}
              className="shrink-0 flex items-center gap-1 px-3 py-2 text-[12px] font-semibold text-[#E8445A] hover:bg-[#FFF5F6] rounded-xl cursor-pointer"
            >
              <RefreshCw className="w-3.5 h-3.5" />
              <span>Refresh</span>
            </button>
          )}
        </div>

        {/* SCHEDULED PLANS & ACCEPTED CHALLENGES */}
        {plansSubTab === 'scheduled' && (
          <div className="space-y-3">
            {scheduledPlans.map((plan) => {
              const linkedMoment = findProofMoment('plan', plan.id, plan.proofMomentId);
              const isVerifier =
                plan.proofStatus === 'pending_verification' &&
                linkedMoment?.proofSubmittedBy !== activeRole;

              return (
                <div
                  key={plan.id}
                  style={{ borderLeftColor: plan.color }}
                  className="w-full bg-white rounded-2xl border-l-[3px] p-3.5 shadow-[0_3px_10px_rgba(0,0,0,0.06)]"
                >
                  <div
                    onClick={() => openActionSheet(plan)}
                    className="flex items-start gap-3.5 cursor-pointer"
                  >
                    <div
                      className="w-11 h-11 rounded-xl flex items-center justify-center shrink-0"
                      style={{ backgroundColor: `${plan.color}20` }}
                    >
                      <PlanItemIcon name={plan.iconName} color={plan.color} />
                    </div>
                    <div className="flex-1 min-w-0">
                      <div className="flex items-center justify-between gap-2">
                        <h3 className="text-[14px] font-semibold text-[#1A1A2E] truncate">
                          {plan.title}
                        </h3>
                        <StatusBadge
                          label={plan.statusLabel}
                          status={plan.status}
                          size="sm"
                        />
                      </div>
                      <p className="text-[12px] text-[#9E9E9E] mt-0.5">{plan.time}</p>
                      <p className="text-[12px] text-[#6B7280] mt-1.5 line-clamp-2 leading-snug">
                        {plan.description}
                      </p>
                      {plan.reasonNote && (
                        <p className="text-[11px] text-[#E67E22] mt-1.5 font-medium">
                          Note: {plan.reasonNote}
                        </p>
                      )}
                    </div>
                  </div>

                  {/* Activity Completion & Proof Check Bar */}
                  <div className="mt-3 pt-2.5 border-t border-[#F5F5F5] flex flex-wrap items-center justify-between gap-2">
                    {plan.proofStatus === 'verified' ? (
                      <span className="inline-flex items-center gap-1.5 text-[11px] font-semibold text-[#27AE60]">
                        <ShieldCheck className="w-3.5 h-3.5" />
                        Completed &amp; partner verified
                      </span>
                    ) : plan.proofStatus === 'pending_verification' ? (
                      <span className="inline-flex items-center gap-1.5 text-[11px] font-semibold text-[#F39C12]">
                        <Clock className="w-3.5 h-3.5" />
                        {isVerifier
                          ? 'Partner uploaded proof — verify now!'
                          : 'Proof posted — awaiting partner check'}
                      </span>
                    ) : plan.proofStatus === 'rejected' ? (
                      <span className="inline-flex items-center gap-1.5 text-[11px] font-semibold text-[#E74C3C]">
                        <XCircle className="w-3.5 h-3.5" />
                        Proof declined — re-upload needed
                      </span>
                    ) : plan.status === 'completed' ? (
                      <span className="text-[11px] text-[#E67E22] font-medium">
                        Self-marked done (add proof to verify)
                      </span>
                    ) : (
                      <span className="text-[11px] text-[#9E9E9E]">
                        Not completed yet
                      </span>
                    )}

                    <div className="flex items-center gap-2">
                      {(linkedMoment || plan.proofStatus !== 'none') && (
                        <button
                          type="button"
                          onClick={() => {
                            setInspectRejectMode(false);
                            setInspectRejectReason('');
                            setInspectingTarget({
                              linkedType: 'plan',
                              linkedId: plan.id,
                              linkedTitle: plan.title,
                              proofStatus: plan.proofStatus,
                              proofMomentId: plan.proofMomentId,
                              isSelfMarkedDone: plan.status === 'completed',
                            });
                          }}
                          className={`px-3 py-1.5 rounded-xl text-[11px] font-semibold flex items-center gap-1 cursor-pointer ${
                            isVerifier
                              ? 'bg-[#27AE60] text-white'
                              : 'bg-[#9B59B6]/10 text-[#9B59B6]'
                          }`}
                        >
                          <Eye className="w-3.5 h-3.5" />
                          <span>{isVerifier ? 'Verify Proof' : 'Check Proof'}</span>
                        </button>
                      )}

                      {plan.proofStatus !== 'verified' && (
                        <button
                          type="button"
                          onClick={() =>
                            setProofTarget({
                              linkedType: 'plan',
                              linkedId: plan.id,
                              linkedTitle: plan.title,
                            })
                          }
                          className="px-3 py-1.5 rounded-xl bg-[#E8445A]/[0.08] text-[#E8445A] text-[11px] font-semibold flex items-center gap-1 cursor-pointer"
                        >
                          <Camera className="w-3.5 h-3.5" />
                          <span>Submit Proof</span>
                        </button>
                      )}
                    </div>
                  </div>
                </div>
              );
            })}

            {/* Accepted Challenges Shown in Scheduled */}
            {scheduledChallenges.length > 0 && (
              <div className="pt-2 space-y-2.5">
                <div className="flex items-center justify-between px-1">
                  <span className="text-[12px] font-bold text-[#9B59B6] flex items-center gap-1.5">
                    <Flame className="w-4 h-4" />
                    Accepted Challenges in Schedule ({scheduledChallenges.length})
                  </span>
                </div>

                {scheduledChallenges.map((ch) => {
                  const linkedMoment = findProofMoment('challenge', ch.id, ch.proofMomentId);
                  const isVerifier =
                    ch.proofStatus === 'pending_verification' &&
                    linkedMoment?.proofSubmittedBy !== activeRole;

                  return (
                    <div
                      key={ch.id}
                      style={{ borderLeftColor: ch.color }}
                      className="w-full bg-white rounded-2xl border-l-[3px] p-3.5 shadow-[0_3px_10px_rgba(0,0,0,0.06)]"
                    >
                      <div className="flex items-start gap-3.5">
                        <div
                          className="w-11 h-11 rounded-xl flex items-center justify-center shrink-0"
                          style={{ backgroundColor: `${ch.color}20` }}
                        >
                          <Flame className="w-5 h-5" style={{ color: ch.color }} />
                        </div>
                        <div className="flex-1 min-w-0">
                          <div className="flex items-center justify-between gap-2">
                            <div className="flex items-center gap-1.5 min-w-0">
                              <span className="px-1.5 py-0.5 rounded bg-[#9B59B6]/10 text-[#9B59B6] text-[10px] font-bold shrink-0">
                                Challenge
                              </span>
                              <h3 className="text-[14px] font-semibold text-[#1A1A2E] truncate">
                                {ch.title}
                              </h3>
                            </div>
                            <StatusBadge
                              label={
                                ch.status === 'completed'
                                  ? 'Verified Done'
                                  : ch.status === 'proof_submitted'
                                  ? 'Proof Pending'
                                  : 'Scheduled'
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
                          <p className="text-[12px] text-[#9E9E9E] mt-0.5">
                            {ch.scheduledTime} · {partnerLabel(ch.createdBy)} →{' '}
                            {partnerLabel(ch.targetPartner)}
                          </p>
                          <p className="text-[12px] text-[#6B7280] mt-1 line-clamp-2 leading-snug">
                            {ch.description}
                          </p>
                          <p className="text-[11px] font-semibold text-[#E8445A] mt-1 flex items-center gap-1">
                            <Trophy className="w-3 h-3" />
                            <span>{ch.rewardOrStake}</span>
                          </p>
                        </div>
                      </div>

                      <div className="mt-3 pt-2.5 border-t border-[#F5F5F5] flex flex-wrap items-center justify-between gap-2">
                        {ch.proofStatus === 'verified' ? (
                          <span className="inline-flex items-center gap-1.5 text-[11px] font-semibold text-[#27AE60]">
                            <ShieldCheck className="w-3.5 h-3.5" />
                            Challenge verified &amp; completed
                          </span>
                        ) : ch.proofStatus === 'pending_verification' ? (
                          <span className="inline-flex items-center gap-1.5 text-[11px] font-semibold text-[#F39C12]">
                            <Clock className="w-3.5 h-3.5" />
                            {isVerifier
                              ? 'Partner uploaded proof — verify now!'
                              : 'Proof posted — awaiting partner check'}
                          </span>
                        ) : (
                          <span className="text-[11px] text-[#9E9E9E]">
                            Accepted — submit proof when completed
                          </span>
                        )}

                        <div className="flex items-center gap-2">
                          {(linkedMoment || ch.proofStatus !== 'none') && (
                            <button
                              type="button"
                              onClick={() => {
                                setInspectRejectMode(false);
                                setInspectRejectReason('');
                                setInspectingTarget({
                                  linkedType: 'challenge',
                                  linkedId: ch.id,
                                  linkedTitle: ch.title,
                                  proofStatus: ch.proofStatus,
                                  proofMomentId: ch.proofMomentId,
                                  isSelfMarkedDone: ch.status === 'completed',
                                });
                              }}
                              className={`px-3 py-1.5 rounded-xl text-[11px] font-semibold flex items-center gap-1 cursor-pointer ${
                                isVerifier
                                  ? 'bg-[#27AE60] text-white'
                                  : 'bg-[#9B59B6]/10 text-[#9B59B6]'
                              }`}
                            >
                              <Eye className="w-3.5 h-3.5" />
                              <span>{isVerifier ? 'Verify Proof' : 'Check Proof'}</span>
                            </button>
                          )}

                          {ch.proofStatus !== 'verified' && (
                            <button
                              type="button"
                              onClick={() =>
                                setProofTarget({
                                  linkedType: 'challenge',
                                  linkedId: ch.id,
                                  linkedTitle: ch.title,
                                })
                              }
                              className="px-3 py-1.5 rounded-xl bg-[#9B59B6]/10 text-[#9B59B6] text-[11px] font-semibold flex items-center gap-1 cursor-pointer"
                            >
                              <Camera className="w-3.5 h-3.5" />
                              <span>Submit Proof</span>
                            </button>
                          )}
                        </div>
                      </div>
                    </div>
                  );
                })}
              </div>
            )}
          </div>
        )}

        {/* PLAN SCHEDULE REQUESTS */}
        {plansSubTab === 'requests' && (
          <div className="space-y-3">
            <div className="flex items-center justify-between bg-white rounded-2xl p-3.5 shadow-[0_3px_10px_rgba(0,0,0,0.05)]">
              <div>
                <p className="text-[13px] font-bold text-[#1A1A2E]">
                  Request a Plan Schedule
                </p>
                <p className="text-[11px] text-[#6B7280]">
                  Send a date/activity request for your partner to accept or reject with a reason.
                </p>
              </div>
              <button
                type="button"
                onClick={() => {
                  setPlanMode('request');
                  setShowCreatePlanModal(true);
                }}
                className="shrink-0 px-3.5 py-2 rounded-xl bg-[#E8445A] text-white text-[12px] font-semibold cursor-pointer"
              >
                + Request
              </button>
            </div>

            {planRequests.length === 0 ? (
              <div className="bg-white rounded-2xl p-8 text-center text-[13px] text-[#6B7280]">
                No plan schedule requests right now.
              </div>
            ) : (
              planRequests.map((req) => {
                const isReceiver = req.requestedTo === activeRole;
                const isPending = req.requestStatus === 'pending';

                return (
                  <div
                    key={req.id}
                    style={{ borderLeftColor: req.color }}
                    className="bg-white rounded-2xl border-l-[3px] p-4 shadow-[0_3px_10px_rgba(0,0,0,0.06)] space-y-2.5"
                  >
                    <div className="flex items-start justify-between gap-2">
                      <div>
                        <p className="text-[11px] font-semibold text-[#9B59B6]">
                          {partnerLabel(req.requestedBy)} → {partnerLabel(req.requestedTo)}
                        </p>
                        <h3 className="text-[15px] font-bold text-[#1A1A2E] mt-0.5">
                          {req.title}
                        </h3>
                        <p className="text-[12px] text-[#9E9E9E]">{req.time}</p>
                      </div>
                      <StatusBadge
                        label={
                          req.requestStatus === 'rejected'
                            ? 'Rejected'
                            : req.requestStatus === 'accepted'
                            ? 'Accepted'
                            : 'Pending'
                        }
                        status={
                          req.requestStatus === 'rejected'
                            ? 'warning'
                            : req.requestStatus === 'accepted'
                            ? 'active'
                            : 'pending'
                        }
                        size="sm"
                      />
                    </div>

                    <p className="text-[12px] text-[#6B7280]">{req.description}</p>

                    {req.rejectionReason && (
                      <div className="p-2.5 rounded-xl bg-[#E74C3C]/[0.07] text-[#E74C3C] text-[12px] font-medium">
                        Rejection reason: &ldquo;{req.rejectionReason}&rdquo;
                      </div>
                    )}

                    {isPending && isReceiver && (
                      <div className="pt-1 space-y-2">
                        <div className="flex items-center gap-2">
                          <button
                            type="button"
                            onClick={() => respondToPlanRequest(req.id, true)}
                            className="flex-1 py-2 rounded-xl bg-[#27AE60] text-white text-[12px] font-semibold flex items-center justify-center gap-1.5 cursor-pointer"
                          >
                            <CheckCircle2 className="w-4 h-4" />
                            <span>Accept Plan</span>
                          </button>
                          <button
                            type="button"
                            onClick={() => {
                              setRejectingItem({ kind: 'plan', id: req.id });
                              setRejectReasonText('');
                            }}
                            className="flex-1 py-2 rounded-xl bg-[#E74C3C]/10 text-[#E74C3C] text-[12px] font-semibold flex items-center justify-center gap-1.5 cursor-pointer"
                          >
                            <XCircle className="w-4 h-4" />
                            <span>Reject with Reason</span>
                          </button>
                        </div>

                        {rejectingItem?.kind === 'plan' &&
                          rejectingItem.id === req.id && (
                            <div className="flex items-center gap-2 pt-1">
                              <input
                                type="text"
                                value={rejectReasonText}
                                onChange={(e) => setRejectReasonText(e.target.value)}
                                placeholder="Enter reason for rejecting..."
                                className="flex-1 px-3 py-2 rounded-xl border border-[#E0E0E0] text-[12px]"
                              />
                              <button
                                type="button"
                                onClick={() => {
                                  if (!rejectReasonText.trim()) return;
                                  respondToPlanRequest(
                                    req.id,
                                    false,
                                    rejectReasonText
                                  );
                                  setRejectingItem(null);
                                }}
                                className="px-3.5 py-2 rounded-xl bg-[#E74C3C] text-white text-[12px] font-semibold cursor-pointer"
                              >
                                Send
                              </button>
                            </div>
                          )}
                      </div>
                    )}

                    {isPending && !isReceiver && (
                      <p className="text-[11px] text-[#9E9E9E] italic">
                        Waiting for {partnerLabel(req.requestedTo)} to respond (switch &ldquo;Acting as&rdquo; above to test receiver view).
                      </p>
                    )}
                  </div>
                );
              })
            )}
          </div>
        )}

        {/* CHALLENGES */}
        {plansSubTab === 'challenges' && (
          <div className="space-y-3">
            <div className="flex items-center justify-between bg-white rounded-2xl p-3.5 shadow-[0_3px_10px_rgba(0,0,0,0.05)]">
              <div>
                <p className="text-[13px] font-bold text-[#1A1A2E]">
                  Couple Challenges
                </p>
                <p className="text-[11px] text-[#6B7280]">
                  Challenge each other, schedule a time, accept/reject with reason, &amp; prove completion.
                </p>
              </div>
              <button
                type="button"
                onClick={() => setShowCreateChallengeModal(true)}
                className="shrink-0 px-3.5 py-2 rounded-xl bg-[#9B59B6] text-white text-[12px] font-semibold cursor-pointer"
              >
                + Challenge
              </button>
            </div>

            {challenges.map((ch: ChallengeItem) => {
              const isReceiver = ch.targetPartner === activeRole;
              const statusBadge: {
                label: string;
                status: 'active' | 'pending' | 'completed' | 'warning' | 'info';
              } =
                ch.status === 'completed'
                  ? { label: 'Verified Done', status: 'active' }
                  : ch.status === 'proof_submitted'
                  ? { label: 'Proof Pending', status: 'pending' }
                  : ch.status === 'accepted'
                  ? { label: 'Scheduled', status: 'info' }
                  : ch.status === 'rejected'
                  ? { label: 'Declined', status: 'warning' }
                  : { label: 'Invited', status: 'pending' };

              return (
                <div
                  key={ch.id}
                  style={{ borderLeftColor: ch.color }}
                  className="bg-white rounded-2xl border-l-[3px] p-4 shadow-[0_3px_10px_rgba(0,0,0,0.06)] space-y-2.5"
                >
                  <div className="flex items-start justify-between gap-2">
                    <div className="flex items-start gap-3">
                      <div
                        className="w-10 h-10 rounded-xl flex items-center justify-center shrink-0"
                        style={{ backgroundColor: `${ch.color}1F` }}
                      >
                        <Flame className="w-5 h-5" style={{ color: ch.color }} />
                      </div>
                      <div>
                        <p className="text-[11px] font-semibold text-[#9B59B6]">
                          {partnerLabel(ch.createdBy)} challenged{' '}
                          {partnerLabel(ch.targetPartner)}
                        </p>
                        <h3 className="text-[15px] font-bold text-[#1A1A2E]">
                          {ch.title}
                        </h3>
                        <p className="text-[11px] text-[#9E9E9E]">{ch.scheduledTime}</p>
                      </div>
                    </div>
                    <StatusBadge
                      label={statusBadge.label}
                      status={statusBadge.status}
                      size="sm"
                    />
                  </div>

                  <p className="text-[12px] text-[#6B7280] leading-relaxed">
                    {ch.description}
                  </p>

                  <div className="flex items-center gap-1.5 text-[11px] font-semibold text-[#E8445A] bg-[#FFF5F6] px-3 py-1.5 rounded-xl">
                    <Trophy className="w-3.5 h-3.5 shrink-0" />
                    <span>Reward / Stake: {ch.rewardOrStake}</span>
                  </div>

                  {ch.rejectionReason && (
                    <div className="p-2.5 rounded-xl bg-[#E74C3C]/[0.07] text-[#E74C3C] text-[12px] font-medium">
                      Decline reason: &ldquo;{ch.rejectionReason}&rdquo;
                    </div>
                  )}

                  {ch.status === 'pending' && isReceiver && (
                    <div className="space-y-2 pt-1">
                      <div className="flex items-center gap-2">
                        <button
                          type="button"
                          onClick={() => respondToChallenge(ch.id, true)}
                          className="flex-1 py-2 rounded-xl bg-[#27AE60] text-white text-[12px] font-semibold cursor-pointer"
                        >
                          Accept Challenge
                        </button>
                        <button
                          type="button"
                          onClick={() => {
                            setRejectingItem({ kind: 'challenge', id: ch.id });
                            setRejectReasonText('');
                          }}
                          className="flex-1 py-2 rounded-xl bg-[#E74C3C]/10 text-[#E74C3C] text-[12px] font-semibold cursor-pointer"
                        >
                          Reject with Reason
                        </button>
                      </div>
                      {rejectingItem?.kind === 'challenge' &&
                        rejectingItem.id === ch.id && (
                          <div className="flex items-center gap-2">
                            <input
                              type="text"
                              value={rejectReasonText}
                              onChange={(e) => setRejectReasonText(e.target.value)}
                              placeholder="Why decline this challenge?"
                              className="flex-1 px-3 py-2 rounded-xl border border-[#E0E0E0] text-[12px]"
                            />
                            <button
                              type="button"
                              onClick={() => {
                                if (!rejectReasonText.trim()) return;
                                respondToChallenge(
                                  ch.id,
                                  false,
                                  rejectReasonText
                                );
                                setRejectingItem(null);
                              }}
                              className="px-3.5 py-2 rounded-xl bg-[#E74C3C] text-white text-[12px] font-semibold cursor-pointer"
                            >
                              Send
                            </button>
                          </div>
                        )}
                    </div>
                  )}

                  {ch.status === 'accepted' && (
                    <div className="flex flex-wrap items-center justify-between gap-2 pt-2 border-t border-[#F5F5F5]">
                      <span className="text-[11px] text-[#27AE60] font-medium">
                        Shown in Scheduled · Submit proof when done
                      </span>
                      <button
                        type="button"
                        onClick={() =>
                          setProofTarget({
                            linkedType: 'challenge',
                            linkedId: ch.id,
                            linkedTitle: ch.title,
                          })
                        }
                        className="px-3 py-1.5 rounded-xl bg-[#E8445A] text-white text-[11px] font-semibold flex items-center gap-1 cursor-pointer"
                      >
                        <Camera className="w-3.5 h-3.5" />
                        <span>Submit Proof</span>
                      </button>
                    </div>
                  )}

                  {(ch.status === 'proof_submitted' || ch.status === 'completed') && (
                    <div className="flex flex-wrap items-center justify-between gap-2 pt-2 border-t border-[#F5F5F5]">
                      <span
                        className={`text-[11px] font-semibold ${
                          ch.status === 'completed' ? 'text-[#27AE60]' : 'text-[#F39C12]'
                        }`}
                      >
                        {ch.status === 'completed'
                          ? 'Completed & verified by partner ✓'
                          : 'Proof posted — ready to check & verify'}
                      </span>
                      <button
                        type="button"
                        onClick={() => {
                          setInspectRejectMode(false);
                          setInspectRejectReason('');
                          setInspectingTarget({
                            linkedType: 'challenge',
                            linkedId: ch.id,
                            linkedTitle: ch.title,
                            proofStatus: ch.proofStatus,
                            proofMomentId: ch.proofMomentId,
                            isSelfMarkedDone: ch.status === 'completed',
                          });
                        }}
                        className="px-3 py-1.5 rounded-xl bg-[#9B59B6]/10 text-[#9B59B6] text-[11px] font-bold flex items-center gap-1 cursor-pointer"
                      >
                        <Eye className="w-3.5 h-3.5" />
                        <span>Check Proof</span>
                      </button>
                    </div>
                  )}
                </div>
              );
            })}

            {/* Suggested Challenges Pool with Refresh & Flip */}
            <div className="pt-3 space-y-2.5">
              <div className="flex items-center justify-between px-1">
                <div>
                  <h3 className="text-[13px] font-bold text-[#1A1A2E]">
                    Suggested Challenges (Flip &amp; Schedule)
                  </h3>
                  <p className="text-[11px] text-[#6B7280]">
                    Ice bath, mud bath &amp; more — flip cards for rules or refresh ideas
                  </p>
                </div>
                <button
                  type="button"
                  onClick={() => {
                    shuffleChallengeSuggestions();
                  }}
                  className="shrink-0 flex items-center gap-1 px-3 py-1.5 rounded-xl bg-white border border-[#FFF5F6] text-[12px] font-semibold text-[#E8445A] hover:bg-[#FFF5F6] shadow-xs cursor-pointer"
                >
                  <RefreshCw className="w-3.5 h-3.5" />
                  <span>Refresh</span>
                </button>
              </div>

              {challengeSuggestions.slice(0, 4).map((item) => (
                <div
                  key={item.id}
                  className="bg-white rounded-[18px] border border-[#FFF5F6] p-4 shadow-[0_4px_12px_rgba(0,0,0,0.05)]"
                >
                  <div className="flex items-center gap-3">
                    <div
                      className="w-10 h-10 rounded-[14px] flex items-center justify-center shrink-0"
                      style={{ backgroundColor: `${item.color}20` }}
                    >
                      <Flame className="w-5 h-5" style={{ color: item.color }} />
                    </div>
                    <div className="flex-1 min-w-0">
                      <h4 className="text-[14px] font-bold text-[#1A1A2E] truncate">
                        {item.title}
                      </h4>
                      <p className="text-[11px] text-[#9E9E9E]">
                        {item.rewardOrStake}
                      </p>
                    </div>
                    <StatusBadge
                      label={item.category}
                      status="info"
                      size="sm"
                    />
                  </div>

                  <p className="mt-2.5 text-[13px] text-[#6B7280] leading-relaxed">
                    {item.summary}
                  </p>
                  <p className="mt-1 text-[11.5px] text-[#9E9E9E] leading-relaxed">
                    {item.details}
                  </p>

                  <div className="mt-3.5 flex items-center justify-between">
                    <button
                      type="button"
                      onClick={() => flipChallengeSuggestion(item.id)}
                      className="flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-[12px] font-semibold text-[#E8445A] hover:bg-[#FFF5F6] cursor-pointer"
                    >
                      <Repeat className="w-4 h-4" />
                      <span>Flip</span>
                    </button>

                    <button
                      type="button"
                      onClick={() => handleScheduleSuggestedChallenge(item)}
                      className="px-3.5 py-2 rounded-xl bg-[#9B59B6]/10 text-[#9B59B6] hover:bg-[#9B59B6]/15 text-[12px] font-bold flex items-center gap-1.5 cursor-pointer"
                    >
                      <Plus className="w-4 h-4" />
                      <span>Schedule Challenge</span>
                    </button>
                  </div>
                </div>
              ))}
            </div>
          </div>
        )}

        {/* LIFE GOALS */}
        {plansSubTab === 'goals' && (
          <div className="space-y-3">
            <div className="flex items-center justify-between bg-white rounded-2xl p-3.5 shadow-[0_3px_10px_rgba(0,0,0,0.05)]">
              <div>
                <p className="text-[13px] font-bold text-[#1A1A2E]">
                  Shared Life Goals
                </p>
                <p className="text-[11px] text-[#6B7280]">
                  Long-term couple dreams &amp; milestones backed by proof in Moments.
                </p>
              </div>
              <button
                type="button"
                onClick={() => setShowCreateGoalModal(true)}
                className="shrink-0 px-3.5 py-2 rounded-xl bg-[#27AE60] text-white text-[12px] font-semibold cursor-pointer"
              >
                + Goal
              </button>
            </div>

            {lifeGoals.map((goal) => {
              const isCreator = goal.createdBy === activeRole;
              const isHiddenSurprise =
                goal.visibility === 'surprise' && !isCreator && goal.status !== 'achieved';

              return (
                <div
                  key={goal.id}
                  style={{ borderLeftColor: isHiddenSurprise ? '#9B59B6' : goal.color }}
                  className="bg-white rounded-2xl border-l-[3px] p-4 shadow-[0_3px_10px_rgba(0,0,0,0.06)] space-y-2.5"
                >
                  <div className="flex items-start justify-between gap-2">
                    <div className="flex items-start gap-3">
                      <div
                        className="w-10 h-10 rounded-xl flex items-center justify-center shrink-0"
                        style={{
                          backgroundColor: isHiddenSurprise
                            ? '#9B59B61F'
                            : `${goal.color}1F`,
                        }}
                      >
                        {isHiddenSurprise ? (
                          <Gift className="w-5 h-5 text-[#9B59B6]" />
                        ) : (
                          <Target className="w-5 h-5" style={{ color: goal.color }} />
                        )}
                      </div>
                      <div>
                        <div className="flex flex-wrap items-center gap-1.5">
                          <span className="text-[11px] font-semibold text-[#6B7280]">
                            {isHiddenSurprise ? 'Secret Goal' : goal.category}
                          </span>
                          <span className="text-[11px] text-[#9E9E9E]">
                            · {isHiddenSurprise ? 'Surprise for you' : `Target: ${goal.targetDate}`}
                          </span>
                          <span
                            className={`inline-flex items-center gap-1 px-1.5 py-0.5 rounded text-[10px] font-bold ${
                              goal.visibility === 'surprise'
                                ? 'bg-[#9B59B6]/10 text-[#9B59B6]'
                                : 'bg-[#27AE60]/10 text-[#27AE60]'
                            }`}
                          >
                            {goal.visibility === 'surprise' ? (
                              <>
                                <Lock className="w-2.5 h-2.5" />
                                Surprise
                              </>
                            ) : (
                              <>
                                <Globe className="w-2.5 h-2.5" />
                                Open
                              </>
                            )}
                          </span>
                        </div>
                        <h3 className="text-[15px] font-bold text-[#1A1A2E] mt-0.5">
                          {isHiddenSurprise
                            ? `🎁 Surprise Life Goal from ${partnerLabel(goal.createdBy)}`
                            : goal.title}
                        </h3>
                      </div>
                    </div>
                    <StatusBadge
                      label={
                        goal.status === 'achieved'
                          ? 'Achieved ✓'
                          : goal.status === 'proof_submitted'
                          ? 'Proof Pending'
                          : isHiddenSurprise
                          ? 'Surprise'
                          : 'In Progress'
                      }
                      status={
                        goal.status === 'achieved'
                          ? 'active'
                          : goal.status === 'proof_submitted'
                          ? 'pending'
                          : 'info'
                      }
                      size="sm"
                    />
                  </div>

                  <p className="text-[12px] text-[#6B7280] leading-relaxed">
                    {isHiddenSurprise
                      ? `Shh! ${partnerLabel(goal.createdBy)} kept this life goal as a surprise. It stays hidden until they switch it to Open or verify its milestone proof.`
                      : goal.description}
                  </p>

                  <div className="pt-2 border-t border-[#F5F5F5] flex flex-wrap items-center justify-between gap-2">
                    {isCreator && goal.status !== 'achieved' && (
                      <button
                        type="button"
                        onClick={() => toggleLifeGoalVisibility(goal.id)}
                        className="px-2.5 py-1 rounded-lg bg-[#F5F5F5] hover:bg-[#ECECEC] text-[11px] font-semibold text-[#1A1A2E] flex items-center gap-1 cursor-pointer"
                      >
                        {goal.visibility === 'surprise' ? (
                          <>
                            <Globe className="w-3 h-3 text-[#27AE60]" />
                            <span>Make Open</span>
                          </>
                        ) : (
                          <>
                            <Lock className="w-3 h-3 text-[#9B59B6]" />
                            <span>Keep Surprise</span>
                          </>
                        )}
                      </button>
                    )}

                    <div className="flex items-center gap-2 ml-auto">
                      {goal.status === 'achieved' ? (
                        <>
                          <span className="text-[11px] font-semibold text-[#27AE60] flex items-center gap-1">
                            <ShieldCheck className="w-3.5 h-3.5" />
                            Milestone verified
                          </span>
                          {goal.proofMomentId && (
                            <button
                              type="button"
                              onClick={() => {
                                setInspectRejectMode(false);
                                setInspectRejectReason('');
                                setInspectingTarget({
                                  linkedType: 'goal',
                                  linkedId: goal.id,
                                  linkedTitle: goal.title,
                                  proofStatus: goal.proofStatus,
                                  proofMomentId: goal.proofMomentId,
                                  isSelfMarkedDone: true,
                                });
                              }}
                              className="px-3 py-1.5 rounded-xl bg-[#27AE60]/12 text-[#27AE60] text-[11px] font-bold flex items-center gap-1 cursor-pointer"
                            >
                              <Eye className="w-3.5 h-3.5" />
                              <span>Check Proof</span>
                            </button>
                          )}
                        </>
                      ) : goal.status === 'proof_submitted' ? (
                        <>
                          <span className="text-[11px] font-semibold text-[#F39C12]">
                            Proof awaiting check
                          </span>
                          <button
                            type="button"
                            onClick={() => {
                              setInspectRejectMode(false);
                              setInspectRejectReason('');
                              setInspectingTarget({
                                linkedType: 'goal',
                                linkedId: goal.id,
                                linkedTitle: goal.title,
                                proofStatus: goal.proofStatus,
                                proofMomentId: goal.proofMomentId,
                              });
                            }}
                            className="px-3 py-1.5 rounded-xl bg-[#9B59B6]/10 text-[#9B59B6] text-[11px] font-bold flex items-center gap-1 cursor-pointer"
                          >
                            <Eye className="w-3.5 h-3.5" />
                            <span>Verify / Check Proof</span>
                          </button>
                        </>
                      ) : isHiddenSurprise ? (
                        <span className="text-[11px] text-[#9B59B6] font-medium">
                          Created by {partnerLabel(goal.createdBy)}
                        </span>
                      ) : (
                        <button
                          type="button"
                          onClick={() =>
                            setProofTarget({
                              linkedType: 'goal',
                              linkedId: goal.id,
                              linkedTitle: goal.title,
                            })
                          }
                          className="px-3 py-1.5 rounded-xl bg-[#27AE60]/12 text-[#27AE60] text-[11px] font-semibold flex items-center gap-1 cursor-pointer"
                        >
                          <Camera className="w-3.5 h-3.5" />
                          <span>Upload Proof</span>
                        </button>
                      )}
                    </div>
                  </div>
                </div>
              );
            })}
          </div>
        )}

        {/* SUGGESTIONS */}
        {plansSubTab === 'suggestions' && (
          <div className="space-y-3">
            {suggestions.slice(0, 4).map((sug) => (
              <div
                key={sug.id}
                className="bg-white rounded-[18px] border border-[#FFF5F6] p-4 shadow-[0_4px_12px_rgba(0,0,0,0.05)]"
              >
                <div className="flex items-center gap-3">
                  <div
                    className="w-10 h-10 rounded-[14px] flex items-center justify-center shrink-0"
                    style={{ backgroundColor: `${sug.color}20` }}
                  >
                    <PlanItemIcon name={sug.iconName} color={sug.color} />
                  </div>
                  <h3 className="flex-1 text-[14px] font-bold text-[#1A1A2E]">
                    {sug.title}
                  </h3>
                  <StatusBadge
                    label={sug.statusLabel}
                    status={sug.status}
                    size="sm"
                  />
                </div>
                <p className="mt-2.5 text-[13px] text-[#6B7280] leading-relaxed">
                  {sug.description}
                </p>
                <div className="mt-4 flex items-center justify-between">
                  <button
                    type="button"
                    onClick={() => flipSuggestion(sug.id)}
                    className="flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-[12px] font-semibold text-[#E8445A] hover:bg-[#FFF5F6] cursor-pointer"
                  >
                    <Repeat className="w-4 h-4" />
                    <span>Flip</span>
                  </button>

                  <button
                    type="button"
                    onClick={() => handleAddSuggestion(sug)}
                    aria-label="Schedule suggestion request"
                    className="w-10 h-10 rounded-xl bg-[#E8445A]/[0.08] text-[#E8445A] hover:bg-[#E8445A]/[0.15] flex items-center justify-center cursor-pointer"
                  >
                    <Plus className="w-5 h-5" />
                  </button>
                </div>
              </div>
            ))}
          </div>
        )}
      </main>

      {/* Plan Action Sheet Modal */}
      {activePlan && (
        <div
          onClick={() => setActivePlan(null)}
          className="fixed inset-0 z-50 bg-black/45 flex items-end sm:items-center justify-center"
        >
          <div
            onClick={(e) => e.stopPropagation()}
            className="w-full sm:max-w-md bg-white rounded-t-[20px] sm:rounded-[20px] overflow-hidden shadow-2xl"
          >
            <div className="flex justify-center pt-3">
              <div className="w-10 h-1 rounded-full bg-gray-300" />
            </div>
            <div className="px-5 pt-4 pb-3 text-center border-b border-[#F0F0F0]">
              <h3 className="text-[17px] font-bold text-[#1A1A2E]">
                {activePlan.title}
              </h3>
              <p className="text-[13px] text-[#9E9E9E] mt-0.5">{activePlan.time}</p>
            </div>

            <div className="divide-y divide-[#F5F5F5]">
              <button
                type="button"
                onClick={() => {
                  const p = activePlan;
                  setActivePlan(null);
                  setProofTarget({
                    linkedType: 'plan',
                    linkedId: p.id,
                    linkedTitle: p.title,
                  });
                }}
                className="w-full px-5 py-3.5 flex items-center gap-3.5 hover:bg-[#FAFAFA] text-left cursor-pointer"
              >
                <div className="w-10 h-10 rounded-[10px] bg-[#E8445A]/12 text-[#E8445A] flex items-center justify-center">
                  <Camera className="w-5 h-5" />
                </div>
                <div className="flex-1">
                  <p className="text-[14px] font-semibold text-[#1A1A2E]">
                    Mark done &amp; upload proof
                  </p>
                  <p className="text-[12px] text-[#9E9E9E]">
                    Post proof moment for partner check
                  </p>
                </div>
                <ChevronRight className="w-4 h-4 text-[#9E9E9E]" />
              </button>

              <button
                type="button"
                onClick={() => {
                  markPlanDone(activePlan.id);
                  setActivePlan(null);
                }}
                className="w-full px-5 py-3.5 flex items-center gap-3.5 hover:bg-[#FAFAFA] text-left cursor-pointer"
              >
                <div className="w-10 h-10 rounded-[10px] bg-[#27AE60]/12 text-[#27AE60] flex items-center justify-center">
                  <CheckCircle2 className="w-5 h-5" />
                </div>
                <div className="flex-1">
                  <p className="text-[14px] font-semibold text-[#1A1A2E]">
                    Mark as done
                  </p>
                  <p className="text-[12px] text-[#9E9E9E]">
                    Complete this activity
                  </p>
                </div>
                <ChevronRight className="w-4 h-4 text-[#9E9E9E]" />
              </button>

              <button
                type="button"
                onClick={() => {
                  setShowReschedule((v) => !v);
                  setShowReasonInput(false);
                }}
                className="w-full px-5 py-3.5 flex items-center gap-3.5 hover:bg-[#FAFAFA] text-left cursor-pointer"
              >
                <div className="w-10 h-10 rounded-[10px] bg-[#2980B9]/12 text-[#2980B9] flex items-center justify-center">
                  <Clock className="w-5 h-5" />
                </div>
                <div className="flex-1">
                  <p className="text-[14px] font-semibold text-[#1A1A2E]">
                    Reschedule
                  </p>
                  <p className="text-[12px] text-[#9E9E9E]">
                    Pick a new date &amp; time
                  </p>
                </div>
                <ChevronRight className="w-4 h-4 text-[#9E9E9E]" />
              </button>

              {showReschedule && (
                <div className="px-5 py-3 bg-[#FAFAFA] space-y-2.5">
                  <div className="grid grid-cols-2 gap-2">
                    <input
                      type="date"
                      value={newDate}
                      onChange={(e) => setNewDate(e.target.value)}
                      className="px-3 py-2 text-[13px] bg-white border border-[#E0E0E0] rounded-xl"
                    />
                    <input
                      type="time"
                      value={newTime}
                      onChange={(e) => setNewTime(e.target.value)}
                      className="px-3 py-2 text-[13px] bg-white border border-[#E0E0E0] rounded-xl"
                    />
                  </div>
                  <button
                    type="button"
                    onClick={() => {
                      reschedulePlan(activePlan.id, `${newDate} • ${newTime}`);
                      setActivePlan(null);
                    }}
                    className="w-full py-2 rounded-xl bg-[#E8445A] text-white text-[13px] font-semibold cursor-pointer"
                  >
                    Save New Time
                  </button>
                </div>
              )}

              <button
                type="button"
                onClick={() => {
                  setShowReasonInput((v) => !v);
                  setShowReschedule(false);
                }}
                className="w-full px-5 py-3.5 flex items-center gap-3.5 hover:bg-[#FAFAFA] text-left cursor-pointer"
              >
                <div className="w-10 h-10 rounded-[10px] bg-[#E67E22]/12 text-[#E67E22] flex items-center justify-center">
                  <MessageSquare className="w-5 h-5" />
                </div>
                <div className="flex-1">
                  <p className="text-[14px] font-semibold text-[#1A1A2E]">
                    Give a reason
                  </p>
                  <p className="text-[12px] text-[#9E9E9E]">
                    Tell your partner why
                  </p>
                </div>
                <ChevronRight className="w-4 h-4 text-[#9E9E9E]" />
              </button>

              {showReasonInput && (
                <div className="px-5 py-3 bg-[#FFF5F6] flex items-center gap-2">
                  <input
                    type="text"
                    value={reasonText}
                    onChange={(e) => setReasonText(e.target.value)}
                    placeholder="Type your reason..."
                    className="flex-1 px-3.5 py-2 rounded-xl bg-white text-[13px] border border-[#E0E0E0] focus:outline-none focus:border-[#E8445A]"
                  />
                  <button
                    type="button"
                    onClick={() => {
                      if (!reasonText.trim()) return;
                      givePlanReason(activePlan.id, reasonText.trim());
                      setActivePlan(null);
                    }}
                    className="p-2.5 rounded-xl bg-[#E8445A] text-white cursor-pointer"
                  >
                    <Send className="w-4 h-4" />
                  </button>
                </div>
              )}
            </div>
          </div>
        </div>
      )}

      {/* Create / Request Plan Modal */}
      {showCreatePlanModal && (
        <div
          onClick={() => setShowCreatePlanModal(false)}
          className="fixed inset-0 z-50 bg-black/45 flex items-end sm:items-center justify-center"
        >
          <form
            onClick={(e) => e.stopPropagation()}
            onSubmit={handlePlanFormSubmit}
            className="w-full sm:max-w-md bg-white rounded-t-[24px] sm:rounded-[24px] p-5 space-y-4 shadow-2xl"
          >
            <div className="flex items-center justify-between">
              <h3 className="text-[18px] font-bold text-[#1A1A2E]">
                {planMode === 'request' ? 'Request a plan schedule' : 'Create a plan'}
              </h3>
              <button
                type="button"
                onClick={() => setShowCreatePlanModal(false)}
                className="p-1 text-[#9E9E9E] cursor-pointer"
              >
                <X className="w-5 h-5" />
              </button>
            </div>

            <div className="grid grid-cols-2 gap-2 p-1 bg-[#F5F5F5] rounded-xl text-[12px] font-semibold">
              <button
                type="button"
                onClick={() => setPlanMode('request')}
                className={`py-2 rounded-lg cursor-pointer ${
                  planMode === 'request'
                    ? 'bg-[#E8445A] text-white'
                    : 'text-[#6B7280]'
                }`}
              >
                Request Partner
              </button>
              <button
                type="button"
                onClick={() => setPlanMode('direct')}
                className={`py-2 rounded-lg cursor-pointer ${
                  planMode === 'direct'
                    ? 'bg-[#E8445A] text-white'
                    : 'text-[#6B7280]'
                }`}
              >
                Schedule Directly
              </button>
            </div>

            <input
              type="text"
              required
              value={createTitle}
              onChange={(e) => setCreateTitle(e.target.value)}
              placeholder="Plan title (e.g. Picnic at the lake)"
              className="w-full px-3.5 py-2.5 rounded-[14px] border border-[#E0E0E0] text-[14px] focus:outline-none focus:border-[#E8445A]"
            />

            <textarea
              value={createDesc}
              onChange={(e) => setCreateDesc(e.target.value)}
              rows={3}
              placeholder="Add details or an idea for the activity"
              className="w-full px-3.5 py-2.5 rounded-[14px] border border-[#E0E0E0] text-[14px] focus:outline-none focus:border-[#E8445A] resize-none"
            />

            <div className="grid grid-cols-2 gap-2.5">
              <input
                type="date"
                value={createDate}
                onChange={(e) => setCreateDate(e.target.value)}
                className="px-3 py-2.5 rounded-xl border border-[#E0E0E0] text-[13px]"
              />
              <input
                type="time"
                value={createTime}
                onChange={(e) => setCreateTime(e.target.value)}
                className="px-3 py-2.5 rounded-xl border border-[#E0E0E0] text-[13px]"
              />
            </div>

            <button
              type="submit"
              className="w-full py-3.5 rounded-2xl bg-[#E8445A] hover:bg-[#d6384d] text-white font-bold text-[14px] cursor-pointer"
            >
              {planMode === 'request' ? 'Send Plan Request' : 'Create plan'}
            </button>
          </form>
        </div>
      )}

      {/* Create Challenge Modal */}
      {showCreateChallengeModal && (
        <div
          onClick={() => setShowCreateChallengeModal(false)}
          className="fixed inset-0 z-50 bg-black/45 flex items-end sm:items-center justify-center"
        >
          <form
            onClick={(e) => e.stopPropagation()}
            onSubmit={handleChallengeSubmit}
            className="w-full sm:max-w-md bg-white rounded-t-[24px] sm:rounded-[24px] p-5 space-y-4 shadow-2xl"
          >
            <div className="flex items-center justify-between">
              <h3 className="text-[18px] font-bold text-[#1A1A2E]">
                Send &amp; Schedule Challenge
              </h3>
              <button
                type="button"
                onClick={() => setShowCreateChallengeModal(false)}
                className="p-1 text-[#9E9E9E] cursor-pointer"
              >
                <X className="w-5 h-5" />
              </button>
            </div>

            <input
              type="text"
              required
              value={chTitle}
              onChange={(e) => setChTitle(e.target.value)}
              placeholder="Challenge title (e.g. Cook blindfolded pasta)"
              className="w-full px-3.5 py-2.5 rounded-[14px] border border-[#E0E0E0] text-[14px]"
            />

            <textarea
              value={chDesc}
              onChange={(e) => setChDesc(e.target.value)}
              rows={2}
              placeholder="Rules or details of the challenge"
              className="w-full px-3.5 py-2.5 rounded-[14px] border border-[#E0E0E0] text-[14px] resize-none"
            />

            <input
              type="text"
              value={chStake}
              onChange={(e) => setChStake(e.target.value)}
              placeholder="Reward / Stake (e.g. Winner chooses next date)"
              className="w-full px-3.5 py-2.5 rounded-[14px] border border-[#E0E0E0] text-[13px]"
            />

            <div className="grid grid-cols-2 gap-2.5">
              <input
                type="date"
                value={chDate}
                onChange={(e) => setChDate(e.target.value)}
                className="px-3 py-2.5 rounded-xl border border-[#E0E0E0] text-[13px]"
              />
              <input
                type="time"
                value={chTime}
                onChange={(e) => setChTime(e.target.value)}
                className="px-3 py-2.5 rounded-xl border border-[#E0E0E0] text-[13px]"
              />
            </div>

            <button
              type="submit"
              className="w-full py-3.5 rounded-2xl bg-[#9B59B6] text-white font-bold text-[14px] cursor-pointer"
            >
              Send Challenge Request
            </button>
          </form>
        </div>
      )}

      {/* Create Life Goal Modal */}
      {showCreateGoalModal && (
        <div
          onClick={() => setShowCreateGoalModal(false)}
          className="fixed inset-0 z-50 bg-black/45 flex items-end sm:items-center justify-center"
        >
          <form
            onClick={(e) => e.stopPropagation()}
            onSubmit={handleGoalSubmit}
            className="w-full sm:max-w-md bg-white rounded-t-[24px] sm:rounded-[24px] p-5 space-y-4 shadow-2xl"
          >
            <div className="flex items-center justify-between">
              <h3 className="text-[18px] font-bold text-[#1A1A2E]">
                Add Shared Life Goal
              </h3>
              <button
                type="button"
                onClick={() => setShowCreateGoalModal(false)}
                className="p-1 text-[#9E9E9E] cursor-pointer"
              >
                <X className="w-5 h-5" />
              </button>
            </div>

            <div className="grid grid-cols-2 gap-2 p-1 bg-[#F5F5F5] rounded-xl text-[12px] font-semibold">
              <button
                type="button"
                onClick={() => setGoalVisibility('open')}
                className={`py-2 rounded-lg flex items-center justify-center gap-1.5 cursor-pointer ${
                  goalVisibility === 'open'
                    ? 'bg-[#27AE60] text-white'
                    : 'text-[#6B7280]'
                }`}
              >
                <Globe className="w-3.5 h-3.5" />
                <span>Open (Both See)</span>
              </button>
              <button
                type="button"
                onClick={() => setGoalVisibility('surprise')}
                className={`py-2 rounded-lg flex items-center justify-center gap-1.5 cursor-pointer ${
                  goalVisibility === 'surprise'
                    ? 'bg-[#9B59B6] text-white'
                    : 'text-[#6B7280]'
                }`}
              >
                <Gift className="w-3.5 h-3.5" />
                <span>Keep Surprise</span>
              </button>
            </div>

            <input
              type="text"
              required
              value={goalTitle}
              onChange={(e) => setGoalTitle(e.target.value)}
              placeholder="Goal title (e.g. Run a half-marathon together)"
              className="w-full px-3.5 py-2.5 rounded-[14px] border border-[#E0E0E0] text-[14px]"
            />

            <div className="grid grid-cols-2 gap-2.5">
              <select
                value={goalCategory}
                onChange={(e) =>
                  setGoalCategory(e.target.value as LifeGoalItem['category'])
                }
                className="px-3 py-2.5 rounded-xl border border-[#E0E0E0] text-[13px] bg-white"
              >
                <option value="Travel">Travel</option>
                <option value="Milestone">Milestone</option>
                <option value="Adventure">Adventure</option>
                <option value="Finance">Finance</option>
                <option value="Habit">Habit</option>
              </select>
              <input
                type="text"
                value={goalTargetDate}
                onChange={(e) => setGoalTargetDate(e.target.value)}
                placeholder="Target (e.g. Fall 2027)"
                className="px-3 py-2.5 rounded-xl border border-[#E0E0E0] text-[13px]"
              />
            </div>

            <textarea
              value={goalDesc}
              onChange={(e) => setGoalDesc(e.target.value)}
              rows={3}
              placeholder="Describe how you will achieve this goal together"
              className="w-full px-3.5 py-2.5 rounded-[14px] border border-[#E0E0E0] text-[14px] resize-none"
            />

            <button
              type="submit"
              className={`w-full py-3.5 rounded-2xl text-white font-bold text-[14px] cursor-pointer ${
                goalVisibility === 'surprise' ? 'bg-[#9B59B6]' : 'bg-[#27AE60]'
              }`}
            >
              {goalVisibility === 'surprise'
                ? 'Save as Surprise Goal'
                : 'Add Open Life Goal'}
            </button>
          </form>
        </div>
      )}

      {/* Submit Activity Proof Modal */}
      {proofTarget && (
        <SubmitProofModal
          linkedType={proofTarget.linkedType}
          linkedId={proofTarget.linkedId}
          linkedTitle={proofTarget.linkedTitle}
          onClose={() => setProofTarget(null)}
        />
      )}

      {/* Activity Completion & Proof Check Modal */}
      {inspectingTarget && (() => {
        const moment = findProofMoment(
          inspectingTarget.linkedType,
          inspectingTarget.linkedId,
          inspectingTarget.proofMomentId
        );
        const canVerify =
          moment &&
          moment.proofStatus === 'pending_verification' &&
          moment.proofSubmittedBy !== activeRole;

        return (
          <div
            onClick={() => setInspectingTarget(null)}
            className="fixed inset-0 z-50 bg-black/50 backdrop-blur-[2px] flex items-end sm:items-center justify-center"
          >
            <div
              onClick={(e) => e.stopPropagation()}
              className="w-full sm:max-w-lg bg-white rounded-t-[28px] sm:rounded-[28px] p-5 space-y-4 shadow-2xl max-h-[88vh] overflow-y-auto"
            >
              <div className="flex items-start justify-between gap-3">
                <div>
                  <span className="inline-flex items-center gap-1 text-[11px] font-semibold text-[#9B59B6] bg-[#9B59B6]/10 px-2.5 py-0.5 rounded-full">
                    <ShieldCheck className="w-3.5 h-3.5" />
                    Activity Completion Check
                  </span>
                  <h3 className="text-[18px] font-extrabold text-[#1A1A2E] mt-1.5">
                    {inspectingTarget.linkedTitle}
                  </h3>
                </div>
                <button
                  type="button"
                  onClick={() => setInspectingTarget(null)}
                  className="w-8 h-8 rounded-full bg-[#F5F5F5] flex items-center justify-center text-[#6B7280] cursor-pointer"
                >
                  <X className="w-4 h-4" />
                </button>
              </div>

              {/* 3-Step Completion Trail */}
              <div className="bg-[#FDF8F8] rounded-2xl p-3.5 space-y-2 border border-[#F0E4E7]">
                <div className="flex items-center gap-2 text-[12px] font-semibold text-[#27AE60]">
                  <CheckCircle2 className="w-4 h-4 shrink-0" />
                  <span>1. Planned / Accepted by partners</span>
                </div>
                <div
                  className={`flex items-center gap-2 text-[12px] font-semibold ${
                    moment ? 'text-[#27AE60]' : 'text-[#9E9E9E]'
                  }`}
                >
                  {moment ? (
                    <CheckCircle2 className="w-4 h-4 shrink-0" />
                  ) : (
                    <Clock className="w-4 h-4 shrink-0" />
                  )}
                  <span>
                    2. Proof Uploaded{' '}
                    {moment
                      ? `by ${partnerLabel(moment.proofSubmittedBy)}`
                      : '(No photo/note proof yet)'}
                  </span>
                </div>
                <div
                  className={`flex items-center gap-2 text-[12px] font-semibold ${
                    moment?.proofStatus === 'verified'
                      ? 'text-[#27AE60]'
                      : moment?.proofStatus === 'rejected'
                      ? 'text-[#E74C3C]'
                      : 'text-[#F39C12]'
                  }`}
                >
                  {moment?.proofStatus === 'verified' ? (
                    <ShieldCheck className="w-4 h-4 shrink-0" />
                  ) : moment?.proofStatus === 'rejected' ? (
                    <XCircle className="w-4 h-4 shrink-0" />
                  ) : (
                    <Clock className="w-4 h-4 shrink-0" />
                  )}
                  <span>
                    3. Partner Verification:{' '}
                    {moment?.proofStatus === 'verified'
                      ? 'Verified Completed ✓'
                      : moment?.proofStatus === 'rejected'
                      ? `Declined (${moment.proofRejectionReason || 'Re-upload requested'})`
                      : moment
                      ? 'Waiting for partner approval'
                      : 'Pending proof upload'}
                  </span>
                </div>
              </div>

              {moment ? (
                <div className="rounded-2xl border border-[#F0F0F0] overflow-hidden bg-white">
                  {moment.imageUrl && (
                    <img
                      src={moment.imageUrl}
                      alt={inspectingTarget.linkedTitle}
                      className="w-full h-48 object-cover"
                    />
                  )}
                  <div className="p-3.5 space-y-1.5">
                    {(moment.proofLocation || moment.proofTimestamp) && (
                      <p className="text-[11px] font-semibold text-[#9B59B6] flex items-center gap-1.5">
                        <MapPin className="w-3.5 h-3.5" />
                        <span>
                          {[moment.proofLocation, moment.proofTimestamp]
                            .filter(Boolean)
                            .join(' · ')}
                        </span>
                      </p>
                    )}
                    <p className="text-[13px] text-[#1A1A2E] leading-relaxed">
                      {moment.text}
                    </p>
                  </div>
                </div>
              ) : (
                <div className="p-4 rounded-2xl bg-[#FFF5F6] text-[12px] text-[#6B7280] text-center">
                  No photo proof uploaded yet. Upload a photo &amp; location check-in so your partner can verify completion.
                </div>
              )}

              {canVerify && moment && (
                <div className="space-y-2 pt-1">
                  <div className="flex items-center gap-2">
                    <button
                      type="button"
                      onClick={() => {
                        verifyProofMoment(moment.id, true);
                        setInspectingTarget(null);
                      }}
                      className="flex-1 py-2.5 rounded-xl bg-[#27AE60] text-white text-[13px] font-semibold flex items-center justify-center gap-1.5 cursor-pointer"
                    >
                      <CheckCircle2 className="w-4 h-4" />
                      <span>Verify &amp; Accept</span>
                    </button>
                    <button
                      type="button"
                      onClick={() => setInspectRejectMode((v) => !v)}
                      className="flex-1 py-2.5 rounded-xl bg-[#E74C3C]/10 text-[#E74C3C] text-[13px] font-semibold flex items-center justify-center gap-1.5 cursor-pointer"
                    >
                      <XCircle className="w-4 h-4" />
                      <span>Decline Proof</span>
                    </button>
                  </div>

                  {inspectRejectMode && (
                    <div className="flex items-center gap-2">
                      <input
                        type="text"
                        value={inspectRejectReason}
                        onChange={(e) => setInspectRejectReason(e.target.value)}
                        placeholder="Why decline? (e.g. upload clear photo)"
                        className="flex-1 px-3 py-2 rounded-xl border border-[#E0E0E0] text-[12px]"
                      />
                      <button
                        type="button"
                        onClick={() => {
                          verifyProofMoment(moment.id, false, inspectRejectReason);
                          setInspectingTarget(null);
                        }}
                        className="px-3.5 py-2 rounded-xl bg-[#E74C3C] text-white text-[12px] font-semibold cursor-pointer"
                      >
                        Send
                      </button>
                    </div>
                  )}
                </div>
              )}

              {moment &&
                moment.proofStatus === 'pending_verification' &&
                moment.proofSubmittedBy === activeRole && (
                  <p className="text-[11px] text-[#9E9E9E] text-center italic">
                    Waiting for {partnerLabel(activeRole === 'male' ? 'female' : 'male')} to verify (switch &ldquo;Acting as&rdquo; above to verify).
                  </p>
                )}

              {(!moment || moment.proofStatus !== 'verified') && (
                <button
                  type="button"
                  onClick={() => {
                    const target = inspectingTarget;
                    setInspectingTarget(null);
                    setProofTarget({
                      linkedType: target.linkedType,
                      linkedId: target.linkedId,
                      linkedTitle: target.linkedTitle,
                    });
                  }}
                  className="w-full py-2.5 rounded-xl bg-[#E8445A]/[0.08] text-[#E8445A] text-[13px] font-semibold flex items-center justify-center gap-1.5 cursor-pointer"
                >
                  <Camera className="w-4 h-4" />
                  <span>{moment ? 'Upload Updated Proof' : 'Upload Photo Proof'}</span>
                </button>
              )}
            </div>
          </div>
        );
      })()}

      {/* Schedule Suggestion Day & Time Request Popup */}
      {schedulingSuggestion && (
        <div
          onClick={() => setSchedulingSuggestion(null)}
          className="fixed inset-0 z-50 bg-black/45 flex items-end sm:items-center justify-center"
        >
          <form
            onClick={(e) => e.stopPropagation()}
            onSubmit={handleRequestSuggestionSubmit}
            className="w-full sm:max-w-md bg-white rounded-t-[24px] sm:rounded-[24px] p-5 space-y-4 shadow-2xl"
          >
            <div className="flex items-start justify-between gap-3">
              <div className="flex items-center gap-3">
                <div
                  className="w-10 h-10 rounded-[14px] flex items-center justify-center shrink-0"
                  style={{ backgroundColor: `${schedulingSuggestion.color}20` }}
                >
                  <PlanItemIcon
                    name={schedulingSuggestion.iconName}
                    color={schedulingSuggestion.color}
                  />
                </div>
                <div>
                  <h3 className="text-[17px] font-bold text-[#1A1A2E]">
                    {schedulingSuggestion.title}
                  </h3>
                  <p className="text-[12px] text-[#6B7280]">
                    Pick day &amp; time to request {partnerLabel(activeRole === 'male' ? 'female' : 'male')}
                  </p>
                </div>
              </div>
              <button
                type="button"
                onClick={() => setSchedulingSuggestion(null)}
                className="p-1 text-[#9E9E9E] cursor-pointer"
              >
                <X className="w-5 h-5" />
              </button>
            </div>

            <div className="grid grid-cols-2 gap-2.5">
              <div>
                <label className="block text-[11px] font-semibold text-[#6B7280] mb-1">
                  Day
                </label>
                <input
                  type="date"
                  required
                  value={sugDate}
                  onChange={(e) => setSugDate(e.target.value)}
                  className="w-full px-3 py-2.5 rounded-xl border border-[#E0E0E0] text-[13px]"
                />
              </div>
              <div>
                <label className="block text-[11px] font-semibold text-[#6B7280] mb-1">
                  Time
                </label>
                <input
                  type="time"
                  required
                  value={sugTime}
                  onChange={(e) => setSugTime(e.target.value)}
                  className="w-full px-3 py-2.5 rounded-xl border border-[#E0E0E0] text-[13px]"
                />
              </div>
            </div>

            <textarea
              value={sugNote}
              onChange={(e) => setSugNote(e.target.value)}
              rows={2}
              placeholder={schedulingSuggestion.description}
              className="w-full px-3.5 py-2.5 rounded-[14px] border border-[#E0E0E0] text-[13px] focus:outline-none focus:border-[#E8445A] resize-none"
            />

            <button
              type="submit"
              className="w-full py-3.5 rounded-2xl bg-[#E8445A] hover:bg-[#d6384d] text-white font-bold text-[14px] cursor-pointer"
            >
              Request
            </button>
          </form>
        </div>
      )}
    </div>
  );
};
