import React from 'react';
import { ArrowLeft, Award, CheckCircle2, Heart, Lock, Sparkles } from 'lucide-react';
import { useApp } from '../context/AppContext';

const LEVEL_TIERS = [
  { level: 1, minXp: 0, title: 'Spark Duo' },
  { level: 2, minXp: 200, title: 'Synced Hearts' },
  { level: 3, minXp: 450, title: 'Adventure Partners' },
  { level: 4, minXp: 750, title: 'Power Couple' },
  { level: 5, minXp: 1100, title: 'Dream Architects' },
  { level: 6, minXp: 1500, title: 'Eternal Legends' },
];

export const CoupleLevelScreen: React.FC = () => {
  const { coupleGameStats, navigate } = useApp();

  return (
    <div className="min-h-screen bg-[#FDF8F8] pb-12 md:pl-22">
      {/* Top Bar */}
      <header className="sticky top-0 z-20 bg-white border-b border-[#F0F0F0]">
        <div className="max-w-3xl mx-auto h-14 px-4 flex items-center justify-between">
          <button
            type="button"
            onClick={() => navigate('profile')}
            aria-label="Back to profile"
            className="w-9 h-9 rounded-full flex items-center justify-center text-[#1A1A2E] hover:bg-[#F5F5F5] cursor-pointer"
          >
            <ArrowLeft className="w-5 h-5" />
          </button>
          <h1 className="text-[17px] font-bold text-[#1A1A2E]">
            Couple Level &amp; Compatibility
          </h1>
          <div className="w-9" />
        </div>
      </header>

      <main className="max-w-3xl mx-auto px-4 pt-4 space-y-4">
        {/* Hero Level & Compatibility Card */}
        <div className="rounded-[22px] bg-gradient-to-br from-[#E8445A] to-[#9B59B6] text-white p-5 shadow-[0_8px_22px_rgba(232,68,90,0.22)] space-y-4">
          <div className="flex items-center justify-between gap-3">
            <div className="flex items-center gap-3">
              <div className="w-12 h-12 rounded-2xl bg-white/20 flex items-center justify-center shrink-0">
                <Award className="w-6 h-6 text-white" />
              </div>
              <div>
                <span className="text-[10px] font-semibold uppercase tracking-wider text-white/80">
                  Couple Rank
                </span>
                <h2 className="text-[19px] font-extrabold leading-tight">
                  Lv.{coupleGameStats.level} · {coupleGameStats.rankTitle}
                </h2>
              </div>
            </div>
            <div className="text-right">
              <span className="text-[24px] font-extrabold leading-none">
                {coupleGameStats.compatibilityPercent}%
              </span>
              <p className="text-[11px] font-semibold text-white/85 mt-0.5">
                Compatibility
              </p>
            </div>
          </div>

          <div className="space-y-1.5">
            <div className="flex items-center justify-between text-[12px] font-semibold text-white/90">
              <span>{coupleGameStats.xp} XP earned</span>
              <span>Next: {coupleGameStats.nextLevelXp} XP</span>
            </div>
            <div className="h-2.5 rounded-full bg-white/25 overflow-hidden">
              <div
                className="h-full rounded-full bg-white transition-all duration-500"
                style={{ width: `${coupleGameStats.levelProgressPercent}%` }}
              />
            </div>
          </div>

          <div className="bg-white/15 rounded-2xl p-3 space-y-1.5">
            <div className="flex items-center justify-between text-[12px] font-semibold">
              <span className="flex items-center gap-1.5">
                <Heart className="w-3.5 h-3.5" fill="currentColor" />
                {coupleGameStats.compatibilityTier}
              </span>
              <span>{coupleGameStats.compatibilityPercent}% Sync</span>
            </div>
            <div className="h-2 rounded-full bg-black/15 overflow-hidden">
              <div
                className="h-full rounded-full bg-[#2ECC71] transition-all duration-500"
                style={{ width: `${coupleGameStats.compatibilityPercent}%` }}
              />
            </div>
          </div>
        </div>

        {/* Male / Female Request & Challenge Acceptance */}
        <div className="bg-white rounded-2xl border-l-[3px] border-[#9B59B6] p-4 shadow-[0_3px_10px_rgba(0,0,0,0.05)] space-y-3">
          <div className="flex items-center justify-between">
            <h3 className="text-[14px] font-bold text-[#1A1A2E]">
              Requests &amp; Challenges Accepted
            </h3>
            <span className="text-[11px] font-semibold text-[#9B59B6]">
              Male / Female
            </span>
          </div>
          <div className="grid grid-cols-2 gap-3">
            <div className="p-3 rounded-xl bg-[#9B59B6]/[0.08]">
              <p className="text-[12px] font-semibold text-[#9B59B6]">
                Arjun (Male)
              </p>
              <p className="text-[22px] font-extrabold text-[#1A1A2E]">
                {coupleGameStats.maleAcceptedCount}
              </p>
              <p className="text-[11px] text-[#6B7280]">Accepted</p>
            </div>
            <div className="p-3 rounded-xl bg-[#E8445A]/[0.08]">
              <p className="text-[12px] font-semibold text-[#E8445A]">
                Priya (Female)
              </p>
              <p className="text-[22px] font-extrabold text-[#1A1A2E]">
                {coupleGameStats.femaleAcceptedCount}
              </p>
              <p className="text-[11px] text-[#6B7280]">Accepted</p>
            </div>
          </div>
        </div>

        {/* XP Breakdown Grid */}
        <div className="grid grid-cols-2 gap-3">
          <div className="bg-white rounded-2xl border-l-[3px] border-[#27AE60] p-3.5 shadow-[0_3px_10px_rgba(0,0,0,0.05)]">
            <p className="text-[11px] font-semibold text-[#6B7280]">
              Activities Done
            </p>
            <p className="text-[21px] font-extrabold text-[#1A1A2E] mt-0.5">
              {coupleGameStats.activitiesCompleted}
            </p>
            <p className="text-[10px] text-[#27AE60] font-semibold">+75 XP each</p>
          </div>

          <div className="bg-white rounded-2xl border-l-[3px] border-[#E8445A] p-3.5 shadow-[0_3px_10px_rgba(0,0,0,0.05)]">
            <p className="text-[11px] font-semibold text-[#6B7280]">
              Plans Implemented
            </p>
            <p className="text-[21px] font-extrabold text-[#1A1A2E] mt-0.5">
              {coupleGameStats.plansImplemented}
            </p>
            <p className="text-[10px] text-[#E8445A] font-semibold">+35 XP each</p>
          </div>

          <div className="bg-white rounded-2xl border-l-[3px] border-[#F39C12] p-3.5 shadow-[0_3px_10px_rgba(0,0,0,0.05)]">
            <p className="text-[11px] font-semibold text-[#6B7280]">
              Life Goals Achieved
            </p>
            <p className="text-[21px] font-extrabold text-[#1A1A2E] mt-0.5">
              {coupleGameStats.goalsAchieved} / {coupleGameStats.totalGoals}
            </p>
            <p className="text-[10px] text-[#F39C12] font-semibold">+110 XP each</p>
          </div>

          <div className="bg-white rounded-2xl border-l-[3px] border-[#2980B9] p-3.5 shadow-[0_3px_10px_rgba(0,0,0,0.05)]">
            <p className="text-[11px] font-semibold text-[#6B7280]">
              Verified Proofs
            </p>
            <p className="text-[21px] font-extrabold text-[#1A1A2E] mt-0.5">
              {coupleGameStats.verifiedProofsCount}
            </p>
            <p className="text-[10px] text-[#2980B9] font-semibold">+40 XP each</p>
          </div>
        </div>

        {/* Couple Rank Roadmap */}
        <div className="bg-white rounded-2xl p-4 shadow-[0_3px_10px_rgba(0,0,0,0.05)] space-y-3">
          <div className="flex items-center justify-between">
            <h3 className="text-[14px] font-bold text-[#1A1A2E] flex items-center gap-1.5">
              <Sparkles className="w-4 h-4 text-[#9B59B6]" />
              <span>Couple Rank Progression</span>
            </h3>
            <span className="text-[11px] font-semibold text-[#6B7280]">
              {coupleGameStats.xp} XP
            </span>
          </div>

          <div className="space-y-2">
            {LEVEL_TIERS.map((tier) => {
              const unlocked = coupleGameStats.level >= tier.level;
              const isCurrent = coupleGameStats.level === tier.level;
              return (
                <div
                  key={tier.level}
                  className={`flex items-center justify-between px-3 py-2.5 rounded-xl border ${
                    isCurrent
                      ? 'bg-[#FFF5F7] border-[#E8445A]'
                      : unlocked
                      ? 'bg-[#F0FDF4] border-[#27AE60]/25'
                      : 'bg-[#F9FAFB] border-[#F3F4F6]'
                  }`}
                >
                  <div className="flex items-center gap-2.5">
                    {unlocked ? (
                      <CheckCircle2
                        className={`w-4 h-4 ${
                          isCurrent ? 'text-[#E8445A]' : 'text-[#27AE60]'
                        }`}
                      />
                    ) : (
                      <Lock className="w-4 h-4 text-[#9E9E9E]" />
                    )}
                    <div>
                      <p className="text-[13px] font-bold text-[#1A1A2E]">
                        Lv.{tier.level} · {tier.title}
                      </p>
                      <p className="text-[11px] text-[#6B7280]">
                        Unlocks at {tier.minXp} XP
                      </p>
                    </div>
                  </div>
                  {isCurrent && (
                    <span className="px-2.5 py-0.5 rounded-full bg-[#E8445A] text-white text-[10px] font-bold">
                      Current
                    </span>
                  )}
                </div>
              );
            })}
          </div>
        </div>
      </main>
    </div>
  );
};
