import React, { useEffect, useState } from 'react';
import {
  ArrowLeft,
  Calendar,
  CheckCircle2,
  Heart,
  HeartCrack,
  MessageSquare,
  Phone,
  Quote,
  Search,
  Send,
  UserCheck,
  UserPlus,
  Users,
  X,
} from 'lucide-react';
import { useApp } from '../context/AppContext';
import { PARTNER_INFO } from '../data/mockData';
import { StatusBadge } from '../components/StatusBadge';

export const PartnerConnectionScreen: React.FC = () => {
  const {
    isPartnerConnected,
    connectedSinceMs,
    connectedSinceLabel,
    disconnectPartner,
    pendingRequests,
    acceptPendingRequest,
    declinePendingRequest,
    addPendingRequest,
    navigate,
  } = useApp();

  const [showDisconnectDialog, setShowDisconnectDialog] = useState(false);
  const [phoneInput, setPhoneInput] = useState('');
  const [isSearching, setIsSearching] = useState(false);
  const [foundUser, setFoundUser] = useState(false);
  const [nowMs, setNowMs] = useState(() => Date.now());

  useEffect(() => {
    if (!isPartnerConnected) return;
    const interval = window.setInterval(() => {
      setNowMs(Date.now());
    }, 1000);
    return () => window.clearInterval(interval);
  }, [isPartnerConnected]);

  const totalSeconds = Math.floor(Math.max(0, nowMs - connectedSinceMs) / 1000);
  const elapsedDays = Math.floor(totalSeconds / 86400);
  const elapsedHours = Math.floor((totalSeconds % 86400) / 3600);
  const elapsedMinutes = Math.floor((totalSeconds % 3600) / 60);
  const elapsedSeconds = totalSeconds % 60;

  const handleSearch = (e: React.FormEvent) => {
    e.preventDefault();
    if (phoneInput.trim().length < 7) return;
    setIsSearching(true);
    setFoundUser(false);
    window.setTimeout(() => {
      setIsSearching(false);
      setFoundUser(true);
    }, 550);
  };

  const handleSendRequest = () => {
    addPendingRequest({
      id: `req-${Date.now()}`,
      name: PARTNER_INFO.connectionCardName,
      phone: phoneInput.trim() || PARTNER_INFO.phone,
      imageUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=400&q=80',
      sentTime: 'Just now',
      message: 'Sent a connection invite 💌',
    });
    setFoundUser(false);
    setPhoneInput('');
  };

  const steps = [
    { icon: Search, title: 'Search', desc: "Enter your partner's phone number" },
    { icon: Send, title: 'Invite', desc: 'Send a connection request' },
    { icon: CheckCircle2, title: 'Connect', desc: "Partner accepts → you're linked!" },
    { icon: Heart, title: 'Share', desc: 'Share timeline & heart pings' },
  ];

  return (
    <div className="min-h-screen bg-[#FFF5F8] pb-28 md:pb-12 md:pl-22">
      <header className="sticky top-0 z-20 bg-gradient-to-r from-[#E91E8C] to-[#6B2D8B] text-white shadow-sm">
        <div className="max-w-2xl mx-auto h-16 px-4 flex items-center justify-between">
          <div className="flex items-center gap-2">
            <button
              type="button"
              onClick={() => navigate('home')}
              className="w-9 h-9 rounded-full flex items-center justify-center hover:bg-white/15 cursor-pointer"
            >
              <ArrowLeft className="w-5 h-5" />
            </button>
            <h1 className="text-[18px] font-bold">Partner Connection</h1>
          </div>
          <Users className="w-[22px] h-[22px]" />
        </div>
      </header>

      <main className="max-w-2xl mx-auto px-4 pt-5 space-y-6">
        {/* Your Connection Section */}
        <section>
          <div className="flex items-center gap-2 mb-3">
            <div className="w-7 h-7 rounded-lg bg-[#E8445A]/12 text-[#E8445A] flex items-center justify-center">
              <Heart className="w-4 h-4" fill="currentColor" />
            </div>
            <h2 className="text-[15px] font-bold text-[#1A1A2E]">Your Connection</h2>
          </div>

          {isPartnerConnected ? (
            <div className="rounded-[20px] bg-gradient-to-br from-[#FFE0EE] to-[#EDD6FF] p-5 shadow-[0_8px_20px_rgba(232,68,90,0.18)]">
              <div className="flex items-center justify-between gap-2">
                <div className="flex flex-col items-center w-20">
                  <div className="w-14 h-14 rounded-full border-[2.5px] border-[#9B59B6] bg-[#9B59B6]/15 flex items-center justify-center text-[20px] font-bold text-[#9B59B6] shadow-sm">
                    M
                  </div>
                  <span className="mt-1.5 text-[11px] font-semibold text-[#333333]">You</span>
                </div>

                <div className="flex flex-col items-center">
                  <div className="p-2.5 rounded-full bg-white shadow-[0_0_14px_rgba(232,68,90,0.3)] animate-soft-pulse">
                    <Heart className="w-7 h-7 text-[#E8445A]" fill="currentColor" />
                  </div>
                  <span className="mt-1.5 text-[11px] font-bold text-[#E8445A]">
                    {elapsedDays} days
                  </span>
                </div>

                <div className="flex flex-col items-center w-20">
                  <img
                    src={PARTNER_INFO.avatarUrl}
                    alt={PARTNER_INFO.connectionCardName}
                    className="w-14 h-14 rounded-full object-cover border-[2.5px] border-[#E8445A] shadow-sm"
                  />
                  <span className="mt-1.5 text-[11px] font-semibold text-[#333333] truncate max-w-full">
                    {PARTNER_INFO.connectionCardName}
                  </span>
                </div>
              </div>

              <div className="mt-4 flex flex-col items-center">
                <StatusBadge label="Active" status="active" size="md" />
                <p className="text-[11px] text-[#777777] mt-1.5">
                  Connected since {connectedSinceLabel}
                </p>

                <div
                  aria-label="Time together timer"
                  className="mt-2.5 bg-white/80 rounded-[14px] px-3 py-2 grid grid-cols-4 divide-x divide-[#E8445A]/15 shadow-[0_2px_10px_rgba(232,68,90,0.1)] w-full max-w-[290px]"
                >
                  {[
                    { value: String(elapsedDays), label: 'Days' },
                    { value: String(elapsedHours).padStart(2, '0'), label: 'Hours' },
                    { value: String(elapsedMinutes).padStart(2, '0'), label: 'Min' },
                    { value: String(elapsedSeconds).padStart(2, '0'), label: 'Sec' },
                  ].map((unit) => (
                    <div key={unit.label} className="flex flex-col items-center px-1.5">
                      <span className="text-[15px] font-bold text-[#E8445A] tabular-nums leading-tight">
                        {unit.value}
                      </span>
                      <span className="text-[9px] font-semibold uppercase tracking-wider text-[#777777] mt-0.5">
                        {unit.label}
                      </span>
                    </div>
                  ))}
                </div>
              </div>

              <div className="mt-4 bg-white/70 rounded-[14px] py-3.5 px-2 grid grid-cols-3 divide-x divide-[#E8445A]/15">
                <div className="flex flex-col items-center">
                  <Heart className="w-4 h-4 text-[#E91E63]" fill="currentColor" />
                  <span className="text-[14px] font-bold text-[#333333] mt-0.5">
                    {PARTNER_INFO.totalHeartPings}
                  </span>
                  <span className="text-[10px] text-[#777777] font-medium">Total Pings</span>
                </div>
                <div className="flex flex-col items-center">
                  <UserCheck className="w-4 h-4 text-[#9B59B6]" />
                  <span className="text-[14px] font-bold text-[#333333] mt-0.5">
                    {PARTNER_INFO.activitiesCompleted}
                  </span>
                  <span className="text-[10px] text-[#777777] font-medium">Activities</span>
                </div>
                <div className="flex flex-col items-center">
                  <Calendar className="w-4 h-4 text-[#E8445A]" />
                  <span className="text-[14px] font-bold text-[#333333] mt-0.5">
                    {elapsedDays}
                  </span>
                  <span className="text-[10px] text-[#777777] font-medium">Days Together</span>
                </div>
              </div>

              <div className="mt-3.5 grid grid-cols-2 gap-2.5">
                <button
                  type="button"
                  onClick={() => navigate('chat')}
                  className="py-2.5 px-4 rounded-full bg-[#E8445A]/25 border border-[#E8445A]/50 text-[#E8445A] text-[12px] font-semibold flex items-center justify-center gap-1.5 hover:bg-[#E8445A]/30 cursor-pointer"
                >
                  <MessageSquare className="w-4 h-4" />
                  <span>Message</span>
                </button>
                <button
                  type="button"
                  onClick={() => setShowDisconnectDialog(true)}
                  className="py-2.5 px-4 rounded-full bg-[#E74C3C]/[0.08] border border-[#E74C3C]/25 text-[#E74C3C] text-[12px] font-semibold flex items-center justify-center gap-1.5 hover:bg-[#E74C3C]/15 cursor-pointer"
                >
                  <HeartCrack className="w-4 h-4" />
                  <span>Disconnect</span>
                </button>
              </div>
            </div>
          ) : (
            <div className="bg-white rounded-[20px] border-l-[3px] border-[#E8445A] p-5 shadow-[0_6px_16px_rgba(232,68,90,0.1)]">
              <div className="flex items-center gap-3 mb-4">
                <div className="w-11 h-11 rounded-full bg-[#E8445A]/10 text-[#E8445A] flex items-center justify-center">
                  <UserPlus className="w-5 h-5" />
                </div>
                <div>
                  <h3 className="text-[15px] font-bold text-[#333333]">Find Your Partner</h3>
                  <p className="text-[12px] text-[#777777]">
                    Enter their phone number to connect
                  </p>
                </div>
              </div>

              <form onSubmit={handleSearch} className="space-y-3">
                <div className="relative">
                  <Phone className="w-4 h-4 text-[#E8445A] absolute left-3.5 top-1/2 -translate-y-1/2" />
                  <input
                    type="tel"
                    value={phoneInput}
                    onChange={(e) => setPhoneInput(e.target.value)}
                    placeholder="+1 (555) 381-9204"
                    className="w-full pl-10 pr-9 py-3 rounded-[14px] bg-[#FAFAFA] border border-[#E0E0E0] text-[14px] focus:outline-none focus:border-[#E8445A]"
                  />
                  {phoneInput && (
                    <button
                      type="button"
                      onClick={() => {
                        setPhoneInput('');
                        setFoundUser(false);
                      }}
                      className="absolute right-3 top-1/2 -translate-y-1/2 text-[#9E9E9E] cursor-pointer"
                    >
                      <X className="w-4 h-4" />
                    </button>
                  )}
                </div>

                <button
                  type="submit"
                  disabled={isSearching || phoneInput.trim().length < 7}
                  className="w-full h-12 rounded-[14px] bg-gradient-to-r from-[#E8445A] to-[#9B59B6] text-white text-[14px] font-semibold flex items-center justify-center gap-2 disabled:opacity-60 cursor-pointer"
                >
                  <Search className="w-4 h-4" />
                  <span>{isSearching ? 'Searching...' : 'Search Partner'}</span>
                </button>
              </form>

              {foundUser && (() => {
                const searchedPhone = phoneInput.trim() || PARTNER_INFO.phone;
                const existingReq = pendingRequests.find(
                  (r) => r.phone === searchedPhone || r.name === PARTNER_INFO.connectionCardName
                );
                const hasRequest = !!existingReq;

                return (
                  <div className="mt-4 p-3.5 rounded-[16px] bg-[#E8F8F0] border-[1.5px] border-[#27AE60]/35 flex items-center gap-3">
                    <div className="w-11 h-11 rounded-full bg-[#27AE60] text-white font-bold text-[18px] flex items-center justify-center">
                      S
                    </div>
                    <div className="flex-1 min-w-0">
                      <p className="text-[14px] font-bold text-[#1A1A2E]">
                        {PARTNER_INFO.connectionCardName}
                      </p>
                      <p className="text-[11.5px] text-[#6B7280]">
                        {searchedPhone}
                      </p>
                    </div>
                    {hasRequest ? (
                      <div className="flex items-center gap-2">
                        <span className="text-[12px] font-semibold text-[#27AE60]">
                          Request Sent
                        </span>
                        <button
                          type="button"
                          onClick={() => declinePendingRequest(existingReq.id)}
                          className="px-2.5 py-1.5 rounded-full bg-[#E74C3C]/12 text-[#E74C3C] text-[11.5px] font-bold hover:bg-[#E74C3C]/20 cursor-pointer"
                        >
                          Cancel
                        </button>
                      </div>
                    ) : (
                      <button
                        type="button"
                        onClick={handleSendRequest}
                        className="px-4 py-2 rounded-full bg-[#E8445A] text-white text-[12.5px] font-bold flex items-center gap-1.5 hover:bg-[#d6384d] cursor-pointer"
                      >
                        <Heart className="w-3.5 h-3.5" fill="currentColor" />
                        <span>Connect</span>
                      </button>
                    )}
                  </div>
                );
              })()}
            </div>
          )}
        </section>

        {/* Pending Requests Section */}
        {pendingRequests.length > 0 && (
          <section>
            <div className="flex items-center gap-2 mb-3">
              <div className="w-7 h-7 rounded-lg bg-[#F39C12]/12 text-[#F39C12] flex items-center justify-center">
                <Send className="w-4 h-4" />
              </div>
              <h2 className="text-[15px] font-bold text-[#1A1A2E]">Pending Requests</h2>
            </div>

            <div className="space-y-3">
              {pendingRequests.map((req) => (
                <div
                  key={req.id}
                  className="bg-white rounded-2xl border-l-[3px] border-[#F39C12] p-3.5 shadow-[0_4px_12px_rgba(243,156,18,0.1)]"
                >
                  <div className="flex items-center gap-3">
                    <img
                      src={req.imageUrl}
                      alt={req.name}
                      className="w-12 h-12 rounded-full object-cover border-2 border-[#E8445A]/30"
                    />
                    <div className="flex-1 min-w-0">
                      <p className="text-[14px] font-bold text-[#333333]">{req.name}</p>
                      <p className="text-[12px] text-[#777777]">{req.phone}</p>
                    </div>
                    <div className="text-right">
                      <StatusBadge label="Pending" status="pending" size="sm" />
                      <p className="text-[10px] text-[#777777] mt-1">{req.sentTime}</p>
                    </div>
                  </div>

                  {req.message && (
                    <div className="mt-2.5 px-3 py-2 rounded-[10px] bg-[#E8445A]/[0.06] flex items-center gap-2 text-[12px] italic text-[#333333]">
                      <Quote className="w-3.5 h-3.5 text-[#E8445A]/60 shrink-0" />
                      <span>{req.message}</span>
                    </div>
                  )}

                  <div className="mt-3 flex items-center justify-end gap-2">
                    <button
                      type="button"
                      onClick={() => declinePendingRequest(req.id)}
                      className="px-3.5 py-1.5 rounded-full bg-[#E74C3C]/[0.08] border border-[#E74C3C]/25 text-[#E74C3C] text-[12px] font-semibold cursor-pointer"
                    >
                      Decline
                    </button>
                    <button
                      type="button"
                      onClick={() => acceptPendingRequest(req.id)}
                      className="px-3.5 py-1.5 rounded-full bg-[#27AE60] text-white text-[12px] font-semibold flex items-center gap-1.5 shadow-sm cursor-pointer"
                    >
                      <Heart className="w-3.5 h-3.5" fill="currentColor" />
                      <span>Accept</span>
                    </button>
                  </div>
                </div>
              ))}
            </div>
          </section>
        )}

        {/* How It Works */}
        <section className="bg-white rounded-2xl p-4 shadow-[0_4px_12px_rgba(232,68,90,0.07)]">
          <h3 className="text-[14px] font-bold text-[#333333] mb-3">How it works</h3>
          <div className="space-y-2.5">
            {steps.map((s, idx) => {
              const Icon = s.icon;
              return (
                <div key={s.title} className="flex items-center gap-2.5 text-[12px]">
                  <span className="w-7 h-7 rounded-full bg-[#E8445A]/10 text-[#E8445A] font-bold flex items-center justify-center shrink-0">
                    {idx + 1}
                  </span>
                  <Icon className="w-[18px] h-[18px] text-[#E8445A] shrink-0" />
                  <p className="text-[#333333]">
                    <span className="font-semibold mr-1.5">{s.title}</span>
                    {s.desc}
                  </p>
                </div>
              );
            })}
          </div>
        </section>
      </main>

      {/* Disconnect Confirmation Dialog */}
      {showDisconnectDialog && (
        <div
          onClick={() => setShowDisconnectDialog(false)}
          className="fixed inset-0 z-50 bg-black/45 flex items-center justify-center p-4"
        >
          <div
            onClick={(e) => e.stopPropagation()}
            className="w-full max-w-sm bg-white rounded-[20px] p-5 shadow-2xl space-y-3"
          >
            <div className="flex items-center gap-2">
              <HeartCrack className="w-5 h-5 text-[#E74C3C]" />
              <h3 className="text-[17px] font-bold text-[#1A1A2E]">Disconnect?</h3>
            </div>
            <p className="text-[13px] text-[#6B7280] leading-relaxed">
              This will remove your connection with {PARTNER_INFO.connectionCardName}. Your shared timeline will no longer be accessible.
            </p>
            <div className="flex justify-end gap-2 pt-2">
              <button
                type="button"
                onClick={() => setShowDisconnectDialog(false)}
                className="px-4 py-2 text-[13px] font-semibold text-[#777777] cursor-pointer"
              >
                Cancel
              </button>
              <button
                type="button"
                onClick={() => {
                  setShowDisconnectDialog(false);
                  disconnectPartner();
                }}
                className="px-4 py-2 text-[13px] font-bold text-[#E74C3C] cursor-pointer"
              >
                Disconnect
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};
