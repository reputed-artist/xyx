import React, { useRef, useState } from 'react';
import {
  BellRing,
  Cake,
  Calendar,
  Camera,
  Check,
  ChevronRight,
  Clock,
  Download,
  Edit2,
  Heart,
  Image as ImageIcon,
  KeyRound,
  Link2,
  Lock,
  LogOut,
  Mail,
  MessageSquare,
  Plus,
  RefreshCw,
  Settings,
  Shield,
  Sparkles,
  Star,
  UserPlus,
  UserX,
  Utensils,
  X,
} from 'lucide-react';
import { useApp } from '../context/AppContext';
import { PARTNER_INFO } from '../data/mockData';
import { SuggestedProfileActivity } from '../types';
import { StatusBadge } from '../components/StatusBadge';

function SuggestedIcon({
  name,
  color,
}: {
  name: SuggestedProfileActivity['iconName'];
  color: string;
}) {
  const props = { className: 'w-5 h-5', style: { color } };
  switch (name) {
    case 'cook':
      return <Utensils {...props} />;
    case 'star':
      return <Star {...props} />;
    case 'mail':
      return <Mail {...props} />;
    default:
      return <Sparkles {...props} />;
  }
}

export const ProfileScreen: React.FC = () => {
  const {
    user,
    updateProfile,
    moments,
    totalHeartPulses,
    plans,
    coupleGameStats,
    isPartnerConnected,
    connectPartner,
    connectedPartnerName,
    profileSuggestions,
    toggleProfileSuggestion,
    shuffleProfileSuggestions,
    settings,
    updateSettings,
    pinEnabled,
    enablePinLock,
    disablePinLock,
    changePinLock,
    lockAppNow,
    signOut,
    navigate,
    showToast,
  } = useApp();

  const coverInputRef = useRef<HTMLInputElement>(null);
  const avatarInputRef = useRef<HTMLInputElement>(null);

  const [previewImage, setPreviewImage] = useState<{ url: string; type: 'cover' | 'avatar' } | null>(null);
  const [showConnectSheet, setShowConnectSheet] = useState(false);
  const [inviteCode, setInviteCode] = useState('');
  const [showSignOutModal, setShowSignOutModal] = useState(false);
  const [showDeleteModal, setShowDeleteModal] = useState(false);
  const [pinModalMode, setPinModalMode] = useState<'enable' | 'disable' | 'change' | null>(null);
  const [currentPinInput, setCurrentPinInput] = useState('');
  const [newPinInput, setNewPinInput] = useState('');
  const [confirmPinInput, setConfirmPinInput] = useState('');
  const [pinError, setPinError] = useState('');

  const handleImageUpload = (
    e: React.ChangeEvent<HTMLInputElement>,
    type: 'cover' | 'avatar'
  ) => {
    const file = e.target.files?.[0];
    if (!file) return;
    const reader = new FileReader();
    reader.onload = () => {
      if (typeof reader.result === 'string') {
        if (type === 'cover') {
          updateProfile({ backgroundPictureUrl: reader.result });
          showToast('Cover wallpaper updated!', 'success');
        } else {
          updateProfile({ avatarUrl: reader.result });
          showToast('Profile photo updated!', 'success');
        }
      }
    };
    reader.readAsDataURL(file);
  };

  const handleConnectSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!inviteCode.trim()) return;
    connectPartner();
    setInviteCode('');
    setShowConnectSheet(false);
  };

  return (
    <div className="min-h-screen bg-[#FDF8F8] pb-28 md:pb-12 md:pl-22">
      <input
        ref={coverInputRef}
        type="file"
        accept="image/*"
        onChange={(e) => handleImageUpload(e, 'cover')}
        className="hidden"
      />
      <input
        ref={avatarInputRef}
        type="file"
        accept="image/*"
        onChange={(e) => handleImageUpload(e, 'avatar')}
        className="hidden"
      />

      {/* Top App Bar */}
      <header className="sticky top-0 z-20 bg-gradient-to-r from-[#E8445A] to-[#C0392B] text-white shadow-sm">
        <div className="max-w-4xl mx-auto h-14 px-4 flex items-center justify-between">
          <h1 className="text-[18px] font-bold">My Profile</h1>
          <button
            type="button"
            onClick={() => {
              document.getElementById('profile-settings')?.scrollIntoView({ behavior: 'smooth' });
            }}
            aria-label="Settings"
            className="w-9 h-9 rounded-full flex items-center justify-center hover:bg-white/15 cursor-pointer"
          >
            <Settings className="w-[22px] h-[22px]" />
          </button>
        </div>
      </header>

      <main className="max-w-4xl mx-auto">
        {/* Hero Cover + Avatar */}
        <section>
          <div className="relative h-36 sm:h-44 bg-gray-200">
            <img
              src={user.backgroundPictureUrl}
              alt="Cover"
              onClick={() =>
                setPreviewImage({ url: user.backgroundPictureUrl, type: 'cover' })
              }
              className="w-full h-full object-cover cursor-pointer"
            />
            <div className="absolute inset-0 bg-gradient-to-b from-transparent to-black/30 pointer-events-none" />

            <button
              type="button"
              onClick={() => coverInputRef.current?.click()}
              aria-label="Edit cover photo"
              className="absolute right-3 bottom-3 w-8 h-8 rounded-full bg-black/50 border-[1.5px] border-white text-white flex items-center justify-center hover:bg-black/70 cursor-pointer"
            >
              <Edit2 className="w-3.5 h-3.5" />
            </button>

            <div className="absolute -bottom-10 left-1/2 -translate-x-1/2">
              <div className="relative w-[86px] h-[86px]">
                <img
                  src={user.avatarUrl}
                  alt={user.displayName}
                  onClick={() =>
                    setPreviewImage({ url: user.avatarUrl, type: 'avatar' })
                  }
                  className="w-[86px] h-[86px] rounded-full object-cover border-[3px] border-white shadow-lg bg-white cursor-pointer"
                />
                <button
                  type="button"
                  onClick={() => avatarInputRef.current?.click()}
                  aria-label="Edit profile photo"
                  className="absolute -right-0.5 -bottom-0.5 w-7 h-7 rounded-full bg-black/60 border-2 border-white text-white flex items-center justify-center hover:bg-black/80 cursor-pointer"
                >
                  <Camera className="w-3.5 h-3.5" />
                </button>
              </div>
            </div>
          </div>

          <div className="pt-12 px-4 text-center flex flex-col items-center">
            <h2 className="text-[20px] font-bold text-[#1A1A2E]">{user.displayName}</h2>
            <p className="text-[13px] text-[#9E9E9E] mt-0.5">
              {user.username.startsWith('@') ? user.username : `@${user.username}`}
            </p>
            <p className="text-[13px] text-[#6B7280] mt-2 max-w-md">{user.bio}</p>

            <div className="mt-3.5 inline-flex items-center gap-1.5 px-4 py-2 rounded-full bg-gradient-to-r from-[#E8445A] to-[#9B59B6] text-white shadow-[0_4px_10px_rgba(232,68,90,0.3)]">
              <Heart className="w-3.5 h-3.5" fill="currentColor" />
              <span className="text-[13px] font-bold">247 Days Together</span>
              <span className="text-[11px] text-white/75">· Since Aug 10, 2024</span>
            </div>

            <button
              type="button"
              onClick={() => navigate('coupleLevel')}
              className="mt-2 inline-flex items-center gap-2 px-3.5 py-1.5 rounded-full bg-white border border-[#9B59B6]/25 text-[12px] font-bold text-[#9B59B6] shadow-xs hover:bg-[#FAF5FF] cursor-pointer"
            >
              <span>Lv.{coupleGameStats.level} · {coupleGameStats.rankTitle}</span>
              <span className="text-[#27AE60]">{coupleGameStats.compatibilityPercent}% Match</span>
              <ChevronRight className="w-3.5 h-3.5 text-[#9B59B6]" />
            </button>
          </div>
        </section>

        <div className="px-4 mt-5 grid grid-cols-1 md:grid-cols-2 gap-4">
          <div className="space-y-4">
            {/* Stats */}
            <div className="bg-white rounded-2xl py-4 px-2 grid grid-cols-3 shadow-[0_4px_12px_rgba(0,0,0,0.06)]">
              <div className="flex flex-col items-center">
                <div className="w-10 h-10 rounded-xl bg-[#E8445A]/10 text-[#E8445A] flex items-center justify-center mb-2">
                  <ImageIcon className="w-5 h-5" />
                </div>
                <span className="text-[20px] font-extrabold text-[#1A1A2E]">
                  {42 + Math.max(0, moments.length - 3)}
                </span>
                <span className="text-[11px] text-[#9E9E9E] font-medium text-center">
                  Moments Shared
                </span>
              </div>

              <div className="flex flex-col items-center">
                <div className="w-10 h-10 rounded-xl bg-[#9B59B6]/10 text-[#9B59B6] flex items-center justify-center mb-2">
                  <Heart className="w-5 h-5" fill="currentColor" />
                </div>
                <span className="text-[20px] font-extrabold text-[#1A1A2E]">
                  {totalHeartPulses}
                </span>
                <span className="text-[11px] text-[#9E9E9E] font-medium text-center">
                  Heart Pulses
                </span>
              </div>

              <div className="flex flex-col items-center">
                <div className="w-10 h-10 rounded-xl bg-[#27AE60]/10 text-[#27AE60] flex items-center justify-center mb-2">
                  <Calendar className="w-5 h-5" />
                </div>
                <span className="text-[20px] font-extrabold text-[#1A1A2E]">
                  {25 + plans.length}
                </span>
                <span className="text-[11px] text-[#9E9E9E] font-medium text-center">
                  Plans Made
                </span>
              </div>
            </div>

            {/* Partner Quick Card */}
            <section>
              <h3 className="text-[15px] font-bold text-[#1A1A2E] mb-2.5">Partner</h3>
              {isPartnerConnected ? (
                <div className="bg-white rounded-2xl border-l-[3px] border-[#E8445A] p-4 shadow-[0_4px_12px_rgba(0,0,0,0.06)] flex items-center gap-3">
                  <div className="relative shrink-0">
                    <img
                      src={PARTNER_INFO.avatarUrl}
                      alt={connectedPartnerName}
                      className="w-[52px] h-[52px] rounded-full object-cover"
                    />
                    <span className="absolute bottom-0 right-0 w-3.5 h-3.5 rounded-full bg-[#27AE60] border-2 border-white" />
                  </div>
                  <div className="flex-1 min-w-0">
                    <div className="flex items-center gap-2">
                      <span className="text-[15px] font-bold text-[#1A1A2E] truncate">
                        {connectedPartnerName}
                      </span>
                      <StatusBadge label="Online" status="active" size="sm" />
                    </div>
                    <p className="text-[12px] text-[#9E9E9E]">{PARTNER_INFO.handle}</p>
                    <div className="mt-1 flex items-center gap-3 text-[11px]">
                      <span className="flex items-center gap-1 text-[#9E9E9E]">
                        <Clock className="w-3 h-3" /> Active {PARTNER_INFO.lastActive}
                      </span>
                      <span className="flex items-center gap-1 text-[#E8445A] font-medium">
                        <Heart className="w-3 h-3" fill="currentColor" />{' '}
                        {PARTNER_INFO.heartsSentToday} hearts today
                      </span>
                    </div>
                  </div>
                  <button
                    type="button"
                    onClick={() => navigate('chat')}
                    aria-label="Message partner"
                    className="p-2.5 rounded-[10px] bg-[#E8445A]/[0.08] text-[#E8445A] hover:bg-[#E8445A]/15 cursor-pointer"
                  >
                    <MessageSquare className="w-[18px] h-[18px]" />
                  </button>
                </div>
              ) : (
                <div className="bg-white rounded-2xl border border-[#E8445A]/20 p-5 text-center shadow-[0_4px_12px_rgba(0,0,0,0.04)]">
                  <div className="w-14 h-14 rounded-full bg-[#E8445A]/[0.08] text-[#E8445A] flex items-center justify-center mx-auto mb-3">
                    <UserPlus className="w-7 h-7" />
                  </div>
                  <h4 className="text-[15px] font-bold text-[#1A1A2E]">
                    No partner connected yet
                  </h4>
                  <p className="text-[12px] text-[#6B7280] mt-1.5 leading-relaxed">
                    Connect with your partner to share a timeline, plan activities, and send heart pulses.
                  </p>
                  <button
                    type="button"
                    onClick={() => setShowConnectSheet(true)}
                    className="mt-4 w-full py-3 rounded-xl bg-[#E8445A] text-white text-[14px] font-semibold flex items-center justify-center gap-2 cursor-pointer"
                  >
                    <Link2 className="w-4 h-4" />
                    <span>Connect Partner</span>
                  </button>
                </div>
              )}
            </section>

            {/* App Suggests */}
            <section>
              <div className="flex items-center justify-between mb-2.5">
                <div className="flex items-center gap-2">
                  <h3 className="text-[15px] font-bold text-[#1A1A2E]">App Suggests</h3>
                  <span className="px-2 py-0.5 rounded-lg bg-[#9B59B6]/10 text-[#9B59B6] text-[10px] font-semibold">
                    ✨ For You
                  </span>
                </div>
                <button
                  type="button"
                  onClick={shuffleProfileSuggestions}
                  className="flex items-center gap-1 text-[13px] font-semibold text-[#E8445A] hover:underline cursor-pointer"
                >
                  <RefreshCw className="w-3.5 h-3.5" />
                  <span>Refresh</span>
                </button>
              </div>

              <div className="space-y-2.5">
                {profileSuggestions.map((act) => (
                  <div
                    key={act.id}
                    style={{ borderLeftColor: act.color }}
                    className="bg-white rounded-[14px] border-l-[3px] p-3.5 shadow-[0_3px_10px_rgba(0,0,0,0.05)] flex items-center gap-3"
                  >
                    <div
                      className="w-10 h-10 rounded-xl flex items-center justify-center shrink-0"
                      style={{ backgroundColor: `${act.color}20` }}
                    >
                      <SuggestedIcon name={act.iconName} color={act.color} />
                    </div>
                    <div className="flex-1 min-w-0">
                      <div className="flex items-center justify-between gap-2">
                        <h4 className="text-[13px] font-semibold text-[#1A1A2E] truncate">
                          {act.title}
                        </h4>
                        <StatusBadge
                          label={act.badgeLabel}
                          status={act.badgeStatus}
                          size="sm"
                        />
                      </div>
                      <p className="text-[11px] text-[#6B7280] mt-1 line-clamp-2">
                        {act.description}
                      </p>
                      <p className="text-[11px] text-[#9E9E9E] mt-1 flex items-center gap-1">
                        <Clock className="w-3 h-3" /> {act.duration}
                      </p>
                    </div>
                    <button
                      type="button"
                      onClick={() => toggleProfileSuggestion(act.id)}
                      aria-label={act.isAdded ? 'Remove activity' : 'Add activity'}
                      className={`p-2 rounded-[10px] transition-colors shrink-0 cursor-pointer ${
                        act.isAdded
                          ? 'bg-[#27AE60]/12 text-[#27AE60]'
                          : 'bg-[#E8445A]/[0.08] text-[#E8445A]'
                      }`}
                    >
                      {act.isAdded ? (
                        <Check className="w-[18px] h-[18px]" />
                      ) : (
                        <Plus className="w-[18px] h-[18px]" />
                      )}
                    </button>
                  </div>
                ))}
              </div>
            </section>
          </div>

          {/* Settings Column */}
          <div id="profile-settings" className="space-y-3">
            <h3 className="text-[15px] font-bold text-[#1A1A2E]">Settings</h3>

            {/* Notifications */}
            <div>
              <p className="text-[11px] font-semibold text-[#9E9E9E] tracking-wider uppercase mb-2 pl-1">
                Notifications
              </p>
              <div className="bg-white rounded-2xl shadow-[0_3px_10px_rgba(0,0,0,0.05)] divide-y divide-gray-100">
                <label className="px-3.5 py-3 flex items-center gap-3 cursor-pointer">
                  <div className="w-9 h-9 rounded-[10px] bg-[#E8445A]/10 text-[#E8445A] flex items-center justify-center">
                    <Heart className="w-4 h-4" fill="currentColor" />
                  </div>
                  <div className="flex-1">
                    <p className="text-[14px] font-medium text-[#1A1A2E]">Heart pulse alerts</p>
                    <p className="text-[11px] text-[#9E9E9E]">When your partner sends a heart</p>
                  </div>
                  <input
                    type="checkbox"
                    checked={settings.heartNotifs}
                    onChange={(e) => updateSettings({ heartNotifs: e.target.checked })}
                    className="w-4 h-4 accent-[#E8445A]"
                  />
                </label>

                <label className="px-3.5 py-3 flex items-center gap-3 cursor-pointer">
                  <div className="w-9 h-9 rounded-[10px] bg-[#27AE60]/10 text-[#27AE60] flex items-center justify-center">
                    <Calendar className="w-4 h-4" />
                  </div>
                  <div className="flex-1">
                    <p className="text-[14px] font-medium text-[#1A1A2E]">Activity reminders</p>
                    <p className="text-[11px] text-[#9E9E9E]">30 min before a planned activity</p>
                  </div>
                  <input
                    type="checkbox"
                    checked={settings.activityNotifs}
                    onChange={(e) => updateSettings({ activityNotifs: e.target.checked })}
                    className="w-4 h-4 accent-[#E8445A]"
                  />
                </label>

                <label className="px-3.5 py-3 flex items-center gap-3 cursor-pointer">
                  <div className="w-9 h-9 rounded-[10px] bg-[#9B59B6]/10 text-[#9B59B6] flex items-center justify-center">
                    <Camera className="w-4 h-4" />
                  </div>
                  <div className="flex-1">
                    <p className="text-[14px] font-medium text-[#1A1A2E]">New moment posted</p>
                    <p className="text-[11px] text-[#9E9E9E]">When partner adds to timeline</p>
                  </div>
                  <input
                    type="checkbox"
                    checked={settings.momentNotifs}
                    onChange={(e) => updateSettings({ momentNotifs: e.target.checked })}
                    className="w-4 h-4 accent-[#E8445A]"
                  />
                </label>

                <label className="px-3.5 py-3 flex items-center gap-3 cursor-pointer">
                  <div className="w-9 h-9 rounded-[10px] bg-[#F39C12]/10 text-[#F39C12] flex items-center justify-center">
                    <Cake className="w-4 h-4" />
                  </div>
                  <div className="flex-1">
                    <p className="text-[14px] font-medium text-[#1A1A2E]">Birthday reminder</p>
                    <p className="text-[11px] text-[#9E9E9E]">Get reminded for your partner&apos;s birthday</p>
                  </div>
                  <input
                    type="checkbox"
                    checked={settings.birthdayNotifs}
                    onChange={(e) => updateSettings({ birthdayNotifs: e.target.checked })}
                    className="w-4 h-4 accent-[#E8445A]"
                  />
                </label>

                <label className="px-3.5 py-3 flex items-center gap-3 cursor-pointer">
                  <div className="w-9 h-9 rounded-[10px] bg-[#2980B9]/10 text-[#2980B9] flex items-center justify-center">
                    <BellRing className="w-4 h-4" />
                  </div>
                  <div className="flex-1">
                    <p className="text-[14px] font-medium text-[#1A1A2E]">Activity request</p>
                    <p className="text-[11px] text-[#9E9E9E]">When partner sends a plan or challenge request</p>
                  </div>
                  <input
                    type="checkbox"
                    checked={settings.activityRequestNotifs}
                    onChange={(e) =>
                      updateSettings({ activityRequestNotifs: e.target.checked })
                    }
                    className="w-4 h-4 accent-[#E8445A]"
                  />
                </label>
              </div>
            </div>

            {/* Privacy & Account */}
            <div>
              <p className="text-[11px] font-semibold text-[#9E9E9E] tracking-wider uppercase mb-2 pl-1">
                Privacy &amp; Account
              </p>
              <div className="bg-white rounded-2xl shadow-[0_3px_10px_rgba(0,0,0,0.05)] divide-y divide-gray-100">
                <div className="px-3.5 py-3 flex items-center gap-3">
                  <div className="w-9 h-9 rounded-[10px] bg-[#E8445A]/10 text-[#E8445A] flex items-center justify-center shrink-0">
                    <KeyRound className="w-4 h-4" />
                  </div>
                  <div className="flex-1 min-w-0">
                    <p className="text-[14px] font-medium text-[#1A1A2E]">
                      4-Digit App PIN Lock
                    </p>
                    <p className="text-[11px] text-[#9E9E9E]">
                      {pinEnabled
                        ? 'Enabled · Ask for PIN when app opens'
                        : 'Disabled · Enable to lock app on open'}
                    </p>
                  </div>
                  <button
                    type="button"
                    role="switch"
                    aria-checked={pinEnabled}
                    onClick={() => {
                      setPinError('');
                      setCurrentPinInput('');
                      setNewPinInput('');
                      setConfirmPinInput('');
                      setPinModalMode(pinEnabled ? 'disable' : 'enable');
                    }}
                    className={`w-11 h-6 rounded-full p-0.5 transition-colors cursor-pointer shrink-0 ${
                      pinEnabled ? 'bg-[#E8445A]' : 'bg-gray-300'
                    }`}
                  >
                    <span
                      className={`block w-5 h-5 rounded-full bg-white shadow transition-transform ${
                        pinEnabled ? 'translate-x-5' : 'translate-x-0'
                      }`}
                    />
                  </button>
                </div>

                {pinEnabled && (
                  <>
                    <button
                      type="button"
                      onClick={() => {
                        setPinError('');
                        setCurrentPinInput('');
                        setNewPinInput('');
                        setConfirmPinInput('');
                        setPinModalMode('change');
                      }}
                      className="w-full px-3.5 py-3 flex items-center gap-3 hover:bg-[#FAFAFA] text-left cursor-pointer"
                    >
                      <div className="w-9 h-9 rounded-[10px] bg-[#9B59B6]/10 text-[#9B59B6] flex items-center justify-center">
                        <Lock className="w-4 h-4" />
                      </div>
                      <span className="flex-1 text-[14px] font-medium text-[#1A1A2E]">
                        Change 4-digit PIN
                      </span>
                      <ChevronRight className="w-4 h-4 text-gray-400" />
                    </button>

                    <button
                      type="button"
                      onClick={lockAppNow}
                      className="w-full px-3.5 py-3 flex items-center gap-3 hover:bg-[#FAFAFA] text-left cursor-pointer"
                    >
                      <div className="w-9 h-9 rounded-[10px] bg-[#27AE60]/10 text-[#27AE60] flex items-center justify-center">
                        <Shield className="w-4 h-4" />
                      </div>
                      <span className="flex-1 text-[14px] font-medium text-[#1A1A2E]">
                        Lock app now
                      </span>
                      <ChevronRight className="w-4 h-4 text-gray-400" />
                    </button>
                  </>
                )}

                <button
                  type="button"
                  onClick={() => showToast('Password update email sent!', 'info')}
                  className="w-full px-3.5 py-3.5 flex items-center gap-3 hover:bg-[#FAFAFA] text-left cursor-pointer"
                >
                  <div className="w-9 h-9 rounded-[10px] bg-[#2980B9]/10 text-[#2980B9] flex items-center justify-center">
                    <Lock className="w-4 h-4" />
                  </div>
                  <span className="flex-1 text-[14px] font-medium text-[#1A1A2E]">
                    Change password
                  </span>
                  <ChevronRight className="w-4 h-4 text-gray-400" />
                </button>

                <button
                  type="button"
                  onClick={() => showToast('All couple moments are private to you & your partner', 'info')}
                  className="w-full px-3.5 py-3.5 flex items-center gap-3 hover:bg-[#FAFAFA] text-left cursor-pointer"
                >
                  <div className="w-9 h-9 rounded-[10px] bg-[#F39C12]/10 text-[#F39C12] flex items-center justify-center">
                    <Shield className="w-4 h-4" />
                  </div>
                  <span className="flex-1 text-[14px] font-medium text-[#1A1A2E]">
                    Privacy settings
                  </span>
                  <ChevronRight className="w-4 h-4 text-gray-400" />
                </button>

                <button
                  type="button"
                  onClick={() => showToast('Export prepared for download!', 'success')}
                  className="w-full px-3.5 py-3.5 flex items-center gap-3 hover:bg-[#FAFAFA] text-left cursor-pointer"
                >
                  <div className="w-9 h-9 rounded-[10px] bg-gray-100 text-[#6B7280] flex items-center justify-center">
                    <Download className="w-4 h-4" />
                  </div>
                  <span className="flex-1 text-[14px] font-medium text-[#1A1A2E]">
                    Export my data
                  </span>
                  <ChevronRight className="w-4 h-4 text-gray-400" />
                </button>
              </div>
            </div>

            {/* Danger Zone */}
            <div>
              <p className="text-[11px] font-semibold text-[#9E9E9E] tracking-wider uppercase mb-2 pl-1">
                Danger Zone
              </p>
              <div className="bg-white rounded-2xl shadow-[0_3px_10px_rgba(0,0,0,0.05)] divide-y divide-gray-100">
                <button
                  type="button"
                  onClick={() => setShowSignOutModal(true)}
                  className="w-full px-3.5 py-3.5 flex items-center gap-3 hover:bg-[#FFF5F6] text-left cursor-pointer"
                >
                  <div className="w-9 h-9 rounded-[10px] bg-[#E74C3C]/10 text-[#E74C3C] flex items-center justify-center">
                    <LogOut className="w-4 h-4" />
                  </div>
                  <span className="flex-1 text-[14px] font-medium text-[#E74C3C]">
                    Sign out
                  </span>
                  <ChevronRight className="w-4 h-4 text-[#E74C3C]/50" />
                </button>

                <button
                  type="button"
                  onClick={() => setShowDeleteModal(true)}
                  className="w-full px-3.5 py-3.5 flex items-center gap-3 hover:bg-[#FFF5F6] text-left cursor-pointer"
                >
                  <div className="w-9 h-9 rounded-[10px] bg-[#E74C3C]/10 text-[#E74C3C] flex items-center justify-center">
                    <UserX className="w-4 h-4" />
                  </div>
                  <span className="flex-1 text-[14px] font-medium text-[#E74C3C]">
                    Delete account
                  </span>
                  <ChevronRight className="w-4 h-4 text-[#E74C3C]/50" />
                </button>
              </div>
            </div>

            <p className="text-center text-[11px] text-gray-400 pt-2">
              CoupleMadness v1.0.0 · Made with ❤️
            </p>
          </div>
        </div>
      </main>

      {/* Fullscreen Image Preview */}
      {previewImage && (
        <div
          onClick={() => setPreviewImage(null)}
          className="fixed inset-0 z-50 bg-black flex items-center justify-center p-4"
        >
          <div className="absolute top-4 right-4 flex items-center gap-2.5">
            <button
              type="button"
              onClick={(e) => {
                e.stopPropagation();
                const type = previewImage.type;
                setPreviewImage(null);
                if (type === 'cover') coverInputRef.current?.click();
                else avatarInputRef.current?.click();
              }}
              className="w-10 h-10 rounded-full bg-white/20 text-white flex items-center justify-center cursor-pointer"
            >
              <Edit2 className="w-5 h-5" />
            </button>
            <button
              type="button"
              onClick={() => setPreviewImage(null)}
              className="w-10 h-10 rounded-full bg-white/20 text-white flex items-center justify-center cursor-pointer"
            >
              <X className="w-5 h-5" />
            </button>
          </div>
          <img
            src={previewImage.url}
            alt="Full preview"
            className="max-w-full max-h-[85vh] object-contain rounded-xl"
          />
        </div>
      )}

      {/* Connect Partner Sheet */}
      {showConnectSheet && (
        <div
          onClick={() => setShowConnectSheet(false)}
          className="fixed inset-0 z-50 bg-black/45 flex items-end sm:items-center justify-center"
        >
          <form
            onClick={(e) => e.stopPropagation()}
            onSubmit={handleConnectSubmit}
            className="w-full sm:max-w-md bg-white rounded-t-[24px] sm:rounded-[24px] p-6 space-y-4 shadow-2xl text-center"
          >
            <div className="w-16 h-16 rounded-full bg-[#E8445A]/10 text-[#E8445A] flex items-center justify-center mx-auto">
              <Heart className="w-8 h-8" fill="currentColor" />
            </div>
            <h3 className="text-[20px] font-bold text-[#1A1A2E]">
              Connect with Your Partner
            </h3>
            <p className="text-[13px] text-[#6B7280] leading-relaxed">
              Enter your partner&apos;s invite code to link your timelines and start sharing moments together.
            </p>
            <div className="p-4 rounded-[14px] bg-[#FFF5F6] text-left">
              <p className="text-[11px] text-[#9E9E9E] font-medium">Your invite code</p>
              <p className="text-[20px] font-extrabold text-[#E8445A] tracking-wider mt-0.5">
                ARJUN-7842
              </p>
            </div>
            <input
              type="text"
              value={inviteCode}
              onChange={(e) => setInviteCode(e.target.value.toUpperCase())}
              placeholder="e.g. PRIYA-1234"
              className="w-full px-4 py-3 rounded-[14px] bg-[#FAFAFA] border border-[#E0E0E0] text-[15px] font-bold tracking-widest focus:outline-none focus:border-[#E8445A]"
            />
            <button
              type="submit"
              className="w-full py-3.5 rounded-[14px] bg-[#E8445A] text-white text-[15px] font-semibold cursor-pointer"
            >
              Connect Partner
            </button>
          </form>
        </div>
      )}

      {/* Sign Out Confirmation */}
      {showSignOutModal && (
        <div
          onClick={() => setShowSignOutModal(false)}
          className="fixed inset-0 z-50 bg-black/45 flex items-center justify-center p-4"
        >
          <div
            onClick={(e) => e.stopPropagation()}
            className="w-full max-w-sm bg-white rounded-[20px] p-5 shadow-2xl space-y-3"
          >
            <h3 className="text-[18px] font-bold text-[#1A1A2E]">Sign Out</h3>
            <p className="text-[14px] text-[#6B7280] leading-relaxed">
              Are you sure you want to sign out? Your data will remain safe.
            </p>
            <div className="flex justify-end gap-2 pt-2">
              <button
                type="button"
                onClick={() => setShowSignOutModal(false)}
                className="px-4 py-2 text-[14px] text-[#6B7280] cursor-pointer"
              >
                Cancel
              </button>
              <button
                type="button"
                onClick={() => {
                  setShowSignOutModal(false);
                  signOut();
                }}
                className="px-4 py-2 rounded-[10px] bg-[#E74C3C] text-white text-[14px] font-semibold cursor-pointer"
              >
                Sign Out
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Delete Account Confirmation */}
      {showDeleteModal && (
        <div
          onClick={() => setShowDeleteModal(false)}
          className="fixed inset-0 z-50 bg-black/45 flex items-center justify-center p-4"
        >
          <div
            onClick={(e) => e.stopPropagation()}
            className="w-full max-w-sm bg-white rounded-[20px] p-5 shadow-2xl space-y-3"
          >
            <h3 className="text-[18px] font-bold text-[#1A1A2E]">Delete Account?</h3>
            <p className="text-[14px] text-[#6B7280] leading-relaxed">
              This will permanently delete your account and all shared moments. This cannot be undone.
            </p>
            <div className="flex justify-end gap-2 pt-2">
              <button
                type="button"
                onClick={() => setShowDeleteModal(false)}
                className="px-4 py-2 text-[14px] text-[#6B7280] cursor-pointer"
              >
                Cancel
              </button>
              <button
                type="button"
                onClick={() => {
                  setShowDeleteModal(false);
                  signOut();
                }}
                className="px-4 py-2 rounded-[10px] bg-[#E74C3C] text-white text-[14px] font-semibold cursor-pointer"
              >
                Delete
              </button>
            </div>
          </div>
        </div>
      )}

      {/* 4-Digit PIN Setup / Disable / Change Modal */}
      {pinModalMode && (
        <div
          onClick={() => setPinModalMode(null)}
          className="fixed inset-0 z-50 bg-black/45 flex items-end sm:items-center justify-center"
        >
          <form
            onClick={(e) => e.stopPropagation()}
            onSubmit={(e) => {
              e.preventDefault();
              setPinError('');

              if (pinModalMode === 'enable') {
                if (!/^\d{4}$/.test(newPinInput)) {
                  setPinError('Please enter a valid 4-digit numeric PIN.');
                  return;
                }
                if (newPinInput !== confirmPinInput) {
                  setPinError('PINs do not match. Try again.');
                  return;
                }
                enablePinLock(newPinInput);
                setPinModalMode(null);
              } else if (pinModalMode === 'disable') {
                if (!/^\d{4}$/.test(currentPinInput)) {
                  setPinError('Enter your current 4-digit PIN.');
                  return;
                }
                const ok = disablePinLock(currentPinInput);
                if (!ok) {
                  setPinError('Incorrect PIN.');
                  return;
                }
                setPinModalMode(null);
              } else if (pinModalMode === 'change') {
                if (!/^\d{4}$/.test(currentPinInput)) {
                  setPinError('Enter your current 4-digit PIN.');
                  return;
                }
                if (!/^\d{4}$/.test(newPinInput)) {
                  setPinError('New PIN must be 4 digits.');
                  return;
                }
                if (newPinInput !== confirmPinInput) {
                  setPinError('New PINs do not match.');
                  return;
                }
                const ok = changePinLock(currentPinInput, newPinInput);
                if (!ok) {
                  setPinError('Current PIN is incorrect.');
                  return;
                }
                setPinModalMode(null);
              }
            }}
            className="w-full sm:max-w-sm bg-white rounded-t-[24px] sm:rounded-[24px] p-6 space-y-4 shadow-2xl"
          >
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2">
                <div className="w-9 h-9 rounded-xl bg-[#E8445A]/10 text-[#E8445A] flex items-center justify-center">
                  <KeyRound className="w-5 h-5" />
                </div>
                <h3 className="text-[17px] font-bold text-[#1A1A2E]">
                  {pinModalMode === 'enable'
                    ? 'Set 4-Digit App PIN'
                    : pinModalMode === 'disable'
                    ? 'Disable App PIN Lock'
                    : 'Change 4-Digit PIN'}
                </h3>
              </div>
              <button
                type="button"
                onClick={() => setPinModalMode(null)}
                className="text-[#9E9E9E] p-1 cursor-pointer"
              >
                <X className="w-5 h-5" />
              </button>
            </div>

            <p className="text-[12px] text-[#6B7280]">
              {pinModalMode === 'enable'
                ? 'Choose a 4-digit PIN. You will be asked for this PIN whenever you open CoupleMadness.'
                : pinModalMode === 'disable'
                ? 'Enter your current 4-digit PIN to turn off the lock screen.'
                : 'Verify your current PIN and enter a new 4-digit PIN.'}
            </p>

            {(pinModalMode === 'disable' || pinModalMode === 'change') && (
              <div>
                <label className="block text-[11px] font-semibold text-[#6B7280] mb-1">
                  Current 4-Digit PIN
                </label>
                <input
                  type="password"
                  inputMode="numeric"
                  maxLength={4}
                  value={currentPinInput}
                  onChange={(e) =>
                    setCurrentPinInput(e.target.value.replace(/\D/g, '').slice(0, 4))
                  }
                  placeholder="••••"
                  className="w-full px-4 py-3 rounded-xl bg-[#FAFAFA] border border-[#E0E0E0] text-[18px] tracking-[0.6em] text-center font-bold focus:outline-none focus:border-[#E8445A]"
                />
              </div>
            )}

            {(pinModalMode === 'enable' || pinModalMode === 'change') && (
              <>
                <div>
                  <label className="block text-[11px] font-semibold text-[#6B7280] mb-1">
                    {pinModalMode === 'change' ? 'New 4-Digit PIN' : 'Enter 4-Digit PIN'}
                  </label>
                  <input
                    type="password"
                    inputMode="numeric"
                    maxLength={4}
                    value={newPinInput}
                    onChange={(e) =>
                      setNewPinInput(e.target.value.replace(/\D/g, '').slice(0, 4))
                    }
                    placeholder="••••"
                    className="w-full px-4 py-3 rounded-xl bg-[#FAFAFA] border border-[#E0E0E0] text-[18px] tracking-[0.6em] text-center font-bold focus:outline-none focus:border-[#E8445A]"
                  />
                </div>

                <div>
                  <label className="block text-[11px] font-semibold text-[#6B7280] mb-1">
                    Confirm 4-Digit PIN
                  </label>
                  <input
                    type="password"
                    inputMode="numeric"
                    maxLength={4}
                    value={confirmPinInput}
                    onChange={(e) =>
                      setConfirmPinInput(e.target.value.replace(/\D/g, '').slice(0, 4))
                    }
                    placeholder="••••"
                    className="w-full px-4 py-3 rounded-xl bg-[#FAFAFA] border border-[#E0E0E0] text-[18px] tracking-[0.6em] text-center font-bold focus:outline-none focus:border-[#E8445A]"
                  />
                </div>
              </>
            )}

            {pinError && (
              <p className="text-[12px] font-semibold text-[#E74C3C] text-center">
                {pinError}
              </p>
            )}

            <button
              type="submit"
              className="w-full py-3 rounded-xl bg-[#E8445A] hover:bg-[#d6384d] text-white text-[14px] font-semibold cursor-pointer"
            >
              {pinModalMode === 'enable'
                ? 'Enable PIN Lock'
                : pinModalMode === 'disable'
                ? 'Disable PIN Lock'
                : 'Update PIN'}
            </button>
          </form>
        </div>
      )}
    </div>
  );
};
