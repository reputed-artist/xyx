import React, { useEffect, useRef, useState } from 'react';
import {
  AlertCircle,
  ArrowLeft,
  AtSign,
  Calendar,
  Camera,
  Check,
  Heart,
  Phone,
  ShieldCheck,
  Smile,
  User,
} from 'lucide-react';
import { useApp } from '../context/AppContext';
import { UserProfile } from '../types';

type AuthStep = 'phone' | 'otp' | 'profile';

const COUNTRY_CODES = [
  { code: '+91', label: 'IN (+91)' },
  { code: '+1', label: 'US (+1)' },
  { code: '+44', label: 'UK (+44)' },
  { code: '+61', label: 'AU (+61)' },
  { code: '+971', label: 'AE (+971)' },
  { code: '+65', label: 'SG (+65)' },
  { code: '+49', label: 'DE (+49)' },
  { code: '+33', label: 'FR (+33)' },
  { code: '+81', label: 'JP (+81)' },
];

const STATUS_PRESETS = [
  '💕 Living our love story',
  '☕ Available',
  '✨ Making memories',
  '🌙 Missing you',
];

const GENDER_OPTIONS: { value: UserProfile['gender']; label: string }[] = [
  { value: 'male', label: 'Male' },
  { value: 'female', label: 'Female' },
];

function normalizePhoneDigits(raw: string): string {
  return raw.replace(/\D/g, '');
}

export const AuthScreen: React.FC = () => {
  const { user, completePhoneAuth, bypassLogin, showToast } = useApp();

  const [step, setStep] = useState<AuthStep>('phone');

  // Step 1: Phone number
  const [countryCode, setCountryCode] = useState('+91');
  const [phoneInput, setPhoneInput] = useState('');
  const [phoneError, setPhoneError] = useState<string | null>(null);
  const [isSendingOtp, setIsSendingOtp] = useState(false);

  // Step 2: OTP
  const [otpDigits, setOtpDigits] = useState<string[]>(['', '', '', '', '', '']);
  const [generatedOtp, setGeneratedOtp] = useState<string>('');
  const [resendTimer, setResendTimer] = useState<number>(30);
  const [otpError, setOtpError] = useState<string | null>(null);
  const [isVerifyingOtp, setIsVerifyingOtp] = useState(false);
  const otpRefs = useRef<Array<HTMLInputElement | null>>([]);

  // Step 3: Profile Setup
  const avatarInputRef = useRef<HTMLInputElement | null>(null);
  const [avatarUrl, setAvatarUrl] = useState<string>('');
  const [name, setName] = useState('');
  const [username, setUsername] = useState('');
  const [usernameEdited, setUsernameEdited] = useState(false);
  const [dob, setDob] = useState('');
  const [gender, setGender] = useState<UserProfile['gender']>('male');
  const [statusLine, setStatusLine] = useState('💕 Living our love story');
  const [profileError, setProfileError] = useState<string | null>(null);
  const [isSavingProfile, setIsSavingProfile] = useState(false);

  const fullPhone = `${countryCode} ${phoneInput.trim()}`.trim();

  const maxDob = (() => {
    const d = new Date();
    d.setFullYear(d.getFullYear() - 13);
    return d.toISOString().split('T')[0];
  })();

  useEffect(() => {
    if (step !== 'otp' || resendTimer <= 0) return;
    const id = window.setInterval(() => {
      setResendTimer((t) => (t > 0 ? t - 1 : 0));
    }, 1000);
    return () => window.clearInterval(id);
  }, [step, resendTimer]);

  const issueOtp = () => {
    const code = String(Math.floor(100000 + Math.random() * 900000));
    setGeneratedOtp(code);
    setOtpDigits(['', '', '', '', '', '']);
    setOtpError(null);
    setResendTimer(30);
    showToast(`Verification code: ${code}`, 'info');
    window.setTimeout(() => {
      otpRefs.current[0]?.focus();
    }, 50);
  };

  const handleSendOtp = async (e: React.FormEvent) => {
    e.preventDefault();
    setPhoneError(null);
    const digits = normalizePhoneDigits(phoneInput);
    if (digits.length < 7 || digits.length > 15) {
      setPhoneError('Enter a valid phone number (7–15 digits)');
      return;
    }
    setIsSendingOtp(true);
    await new Promise((r) => setTimeout(r, 250));
    setIsSendingOtp(false);
    setStep('otp');
    issueOtp();
  };

  const handleOtpChange = (index: number, raw: string) => {
    const digitsOnly = raw.replace(/\D/g, '');
    setOtpError(null);
    if (!digitsOnly) {
      setOtpDigits((prev) => {
        const next = [...prev];
        next[index] = '';
        return next;
      });
      return;
    }
    if (digitsOnly.length > 1) {
      const sliced = digitsOnly.slice(0, 6).split('');
      setOtpDigits((prev) => {
        const next = [...prev];
        for (let i = 0; i < 6; i++) {
          next[i] = sliced[i] ?? '';
        }
        return next;
      });
      const focusIdx = Math.min(5, sliced.length - 1);
      otpRefs.current[focusIdx]?.focus();
      return;
    }
    setOtpDigits((prev) => {
      const next = [...prev];
      next[index] = digitsOnly;
      return next;
    });
    if (index < 5) {
      otpRefs.current[index + 1]?.focus();
    }
  };

  const handleOtpKeyDown = (index: number, e: React.KeyboardEvent<HTMLInputElement>) => {
    if (e.key === 'Backspace' && !otpDigits[index] && index > 0) {
      otpRefs.current[index - 1]?.focus();
    }
  };

  const handleOtpPaste = (e: React.ClipboardEvent<HTMLInputElement>) => {
    const pasted = e.clipboardData.getData('text').replace(/\D/g, '').slice(0, 6);
    if (!pasted) return;
    e.preventDefault();
    const next = ['', '', '', '', '', ''];
    for (let i = 0; i < pasted.length; i++) {
      next[i] = pasted[i];
    }
    setOtpDigits(next);
    setOtpError(null);
    otpRefs.current[Math.min(5, pasted.length - 1)]?.focus();
  };

  const prepareProfileStep = () => {
    const enteredDigits = normalizePhoneDigits(fullPhone);
    const savedDigits = normalizePhoneDigits(user.phone || '');
    const isReturningUser =
      Boolean(savedDigits) &&
      (enteredDigits === savedDigits || enteredDigits.endsWith(savedDigits) || savedDigits.endsWith(enteredDigits));

    if (isReturningUser) {
      setAvatarUrl(user.avatarUrl || '');
      setName(user.displayName || '');
      setUsername(user.username || '');
      setUsernameEdited(Boolean(user.username));
      setDob(user.dob || '');
      setGender(user.gender === 'female' ? 'female' : 'male');
      setStatusLine(user.statusLine || '💕 Living our love story');
    } else {
      setAvatarUrl('');
      setName('');
      setUsername('');
      setUsernameEdited(false);
      setDob('');
      setGender('male');
      setStatusLine('💕 Living our love story');
    }
    setProfileError(null);
  };

  const handleVerifyOtp = async (e: React.FormEvent) => {
    e.preventDefault();
    setOtpError(null);
    const entered = otpDigits.join('');
    if (entered.length < 6) {
      setOtpError('Enter the 6-digit verification code');
      return;
    }
    if (entered !== generatedOtp && entered !== '123456') {
      setOtpError('Incorrect OTP code. Please check and try again.');
      return;
    }
    setIsVerifyingOtp(true);
    await new Promise((r) => setTimeout(r, 250));
    setIsVerifyingOtp(false);
    prepareProfileStep();
    setStep('profile');
    showToast('Phone number verified!', 'success');
  };

  const handleAvatarUpload = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    const reader = new FileReader();
    reader.onload = () => {
      if (typeof reader.result === 'string') {
        setAvatarUrl(reader.result);
      }
    };
    reader.readAsDataURL(file);
  };

  const handleNameChange = (val: string) => {
    setName(val);
    if (!usernameEdited) {
      const suggested = val
        .trim()
        .toLowerCase()
        .replace(/[^a-z0-9]+/g, '_')
        .replace(/^_+|_+$/g, '');
      setUsername(suggested);
    }
  };

  const handleProfileSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setProfileError(null);
    if (name.trim().length < 2) {
      setProfileError('Please enter your name (at least 2 characters)');
      return;
    }
    const cleanUsername = username.trim().replace(/^@+/, '');
    if (!/^[a-zA-Z0-9_]{3,}$/.test(cleanUsername)) {
      setProfileError('Username must be 3+ letters, numbers, or underscores');
      return;
    }
    if (!dob.trim()) {
      setProfileError('Please select your date of birth');
      return;
    }

    setIsSavingProfile(true);
    await completePhoneAuth({
      phone: fullPhone,
      displayName: name,
      username: cleanUsername,
      dob,
      gender,
      statusLine,
      avatarUrl: avatarUrl || undefined,
    });
    setIsSavingProfile(false);
  };

  return (
    <div className="min-h-screen bg-[#FDF8F8] flex items-center justify-center px-5 py-8">
      <div className="w-full max-w-[460px] bg-white p-6 sm:p-8 rounded-3xl shadow-[0_8px_32px_rgba(0,0,0,0.08)]">
        {/* Step Progress Indicator */}
        <div className="flex items-center justify-between mb-6">
          {step !== 'phone' ? (
            <button
              type="button"
              onClick={() => setStep(step === 'profile' ? 'otp' : 'phone')}
              aria-label="Back"
              className="min-w-[44px] min-h-[44px] -ml-2 rounded-full flex items-center justify-center text-[#6B7280] hover:bg-[#F5F5F5] cursor-pointer"
            >
              <ArrowLeft className="w-5 h-5" />
            </button>
          ) : (
            <div className="w-11" />
          )}

          <div className="flex items-center gap-1.5">
            {(['phone', 'otp', 'profile'] as AuthStep[]).map((s, idx) => {
              const currentIdx = step === 'phone' ? 0 : step === 'otp' ? 1 : 2;
              const active = idx <= currentIdx;
              return (
                <span
                  key={s}
                  className={`h-1.5 rounded-full transition-all ${
                    idx === currentIdx
                      ? 'w-7 bg-[#E8445A]'
                      : active
                      ? 'w-4 bg-[#E8445A]/45'
                      : 'w-4 bg-[#E5E7EB]'
                  }`}
                />
              );
            })}
          </div>

          <div className="w-11" />
        </div>

        {/* Brand Header (Phone & OTP steps) */}
        {step !== 'profile' && (
          <div className="flex flex-col items-center text-center mb-7">
            <div className="relative w-20 h-20 flex items-center justify-center mb-4">
              <div className="absolute inset-0 bg-[#E8445A] animate-blob shadow-lg shadow-[#E8445A]/30" />
              {step === 'phone' ? (
                <Heart className="relative w-9 h-9 text-white" fill="currentColor" />
              ) : (
                <ShieldCheck className="relative w-9 h-9 text-white" />
              )}
            </div>
            <h1 className="text-[24px] font-extrabold text-[#1A1A2E] tracking-tight">
              {step === 'phone' ? 'Enter your phone number' : 'Verify your number'}
            </h1>
            <p className="text-[13.5px] text-[#6B7280] mt-1.5 max-w-xs leading-relaxed">
              {step === 'phone'
                ? 'CoupleMadness will send an SMS code to verify your phone number.'
                : `Enter the 6-digit code sent to ${fullPhone}`}
            </p>
          </div>
        )}

        {/* STEP 1: PHONE NUMBER */}
        {step === 'phone' && (
          <form onSubmit={handleSendOtp} className="space-y-4">
            <div>
              <label className="block text-[12px] font-medium text-[#6B7280] mb-1.5">
                Phone number
              </label>
              <div className="flex items-stretch gap-2">
                <select
                  value={countryCode}
                  onChange={(e) => setCountryCode(e.target.value)}
                  aria-label="Country code"
                  className="px-3 py-3 text-[13.5px] font-semibold text-[#1A1A2E] bg-[#FAFAFA] border border-[#E0E0E0] rounded-[14px] focus:outline-none focus:border-[#E8445A] shrink-0"
                >
                  {COUNTRY_CODES.map((c) => (
                    <option key={c.code} value={c.code}>
                      {c.label}
                    </option>
                  ))}
                </select>
                <div className="relative flex-1">
                  <Phone className="w-4 h-4 text-[#9E9E9E] absolute left-3.5 top-1/2 -translate-y-1/2" />
                  <input
                    type="tel"
                    inputMode="tel"
                    autoFocus
                    value={phoneInput}
                    onChange={(e) => {
                      setPhoneInput(e.target.value);
                      setPhoneError(null);
                    }}
                    placeholder="98765 43210"
                    className="w-full pl-10 pr-4 py-3 text-[15px] font-medium tracking-wide bg-[#FAFAFA] border border-[#E0E0E0] rounded-[14px] focus:outline-none focus:border-[#E8445A] focus:ring-2 focus:ring-[#E8445A]/15"
                  />
                </div>
              </div>
            </div>

            {phoneError && (
              <div className="flex items-center gap-2 px-3 py-2.5 rounded-[10px] bg-[#E74C3C]/10 border border-[#E74C3C]/30 text-[#E74C3C] text-[12px] font-medium">
                <AlertCircle className="w-4 h-4 shrink-0" />
                <span>{phoneError}</span>
              </div>
            )}

            <button
              type="submit"
              disabled={isSendingOtp}
              className="w-full min-h-[48px] py-3.5 rounded-[14px] bg-[#E8445A] hover:bg-[#d6384d] disabled:opacity-60 text-white text-[15px] font-semibold transition-colors cursor-pointer"
            >
              {isSendingOtp ? 'Sending OTP...' : 'Next'}
            </button>

            <div className="pt-2 text-center">
              <button
                type="button"
                onClick={bypassLogin}
                className="min-h-[44px] px-4 text-[13px] font-semibold text-[#6B7280] hover:text-[#E8445A] cursor-pointer"
              >
                Continue as Demo User
              </button>
            </div>
          </form>
        )}

        {/* STEP 2: OTP VERIFICATION */}
        {step === 'otp' && (
          <form onSubmit={handleVerifyOtp} className="space-y-4">
            <div className="text-center -mt-3 mb-2">
              <button
                type="button"
                onClick={() => setStep('phone')}
                className="text-[13px] font-semibold text-[#E8445A] hover:underline cursor-pointer"
              >
                Wrong number?
              </button>
            </div>

            <div className="grid grid-cols-6 gap-2 sm:gap-2.5">
              {otpDigits.map((digit, idx) => (
                <input
                  key={idx}
                  ref={(el) => {
                    otpRefs.current[idx] = el;
                  }}
                  type="text"
                  inputMode="numeric"
                  maxLength={6}
                  value={digit}
                  onChange={(e) => handleOtpChange(idx, e.target.value)}
                  onKeyDown={(e) => handleOtpKeyDown(idx, e)}
                  onPaste={idx === 0 ? handleOtpPaste : undefined}
                  aria-label={`OTP digit ${idx + 1}`}
                  className="w-full h-12 sm:h-13 text-center text-[19px] font-bold text-[#1A1A2E] bg-[#FAFAFA] border border-[#E0E0E0] rounded-[12px] focus:outline-none focus:border-[#E8445A] focus:ring-2 focus:ring-[#E8445A]/15 tabular-nums"
                />
              ))}
            </div>

            <div className="px-3.5 py-2.5 rounded-[12px] bg-[#9B59B6]/[0.07] border border-[#9B59B6]/20 flex items-center justify-between text-[12.5px]">
              <span className="text-[#6B7280]">SMS Code (Demo):</span>
              <span className="font-mono font-bold text-[#9B59B6] tracking-widest">
                {generatedOtp}
              </span>
            </div>

            {otpError && (
              <div className="flex items-center gap-2 px-3 py-2.5 rounded-[10px] bg-[#E74C3C]/10 border border-[#E74C3C]/30 text-[#E74C3C] text-[12px] font-medium">
                <AlertCircle className="w-4 h-4 shrink-0" />
                <span>{otpError}</span>
              </div>
            )}

            <button
              type="submit"
              disabled={isVerifyingOtp}
              className="w-full min-h-[48px] py-3.5 rounded-[14px] bg-[#E8445A] hover:bg-[#d6384d] disabled:opacity-60 text-white text-[15px] font-semibold transition-colors cursor-pointer"
            >
              {isVerifyingOtp ? 'Verifying...' : 'Verify & Proceed'}
            </button>

            <div className="text-center pt-1">
              {resendTimer > 0 ? (
                <p className="text-[12.5px] text-[#9E9E9E] tabular-nums">
                  Resend code in {resendTimer}s
                </p>
              ) : (
                <button
                  type="button"
                  onClick={issueOtp}
                  className="min-h-[44px] px-4 text-[13px] font-semibold text-[#E8445A] hover:underline cursor-pointer"
                >
                  Resend OTP
                </button>
              )}
            </div>
          </form>
        )}

        {/* STEP 3: PROFILE INFO */}
        {step === 'profile' && (
          <form onSubmit={handleProfileSubmit} className="space-y-4">
            <div className="text-center mb-2">
              <h1 className="text-[22px] font-extrabold text-[#1A1A2E] tracking-tight">
                Profile Info
              </h1>
              <p className="text-[13px] text-[#6B7280] mt-1">
                Please provide your photo and details to finish setting up.
              </p>
            </div>

            {/* 1. Profile Picture */}
            <div className="flex flex-col items-center">
              <input
                ref={avatarInputRef}
                type="file"
                accept="image/*"
                onChange={handleAvatarUpload}
                className="hidden"
              />
              <button
                type="button"
                onClick={() => avatarInputRef.current?.click()}
                aria-label="Choose profile picture"
                className="relative w-24 h-24 rounded-full bg-[#FDF2F4] border-2 border-[#E8445A]/25 flex items-center justify-center overflow-visible cursor-pointer group"
              >
                {avatarUrl ? (
                  <img
                    src={avatarUrl}
                    alt="Profile preview"
                    className="w-full h-full rounded-full object-cover"
                  />
                ) : (
                  <User className="w-10 h-10 text-[#E8445A]/65" />
                )}
                <span className="absolute -right-0.5 -bottom-0.5 w-8 h-8 rounded-full bg-[#E8445A] border-2 border-white text-white flex items-center justify-center shadow">
                  <Camera className="w-4 h-4" />
                </span>
              </button>
              <span className="text-[11.5px] font-medium text-[#9E9E9E] mt-2">
                Tap to add profile picture
              </span>
            </div>

            {/* 2. Name */}
            <div>
              <label className="block text-[12px] font-medium text-[#6B7280] mb-1">
                Name
              </label>
              <div className="relative">
                <User className="w-4 h-4 text-[#9E9E9E] absolute left-3.5 top-1/2 -translate-y-1/2" />
                <input
                  type="text"
                  value={name}
                  onChange={(e) => handleNameChange(e.target.value)}
                  placeholder="Arjun Sharma"
                  className="w-full pl-10 pr-4 py-2.5 text-[14px] bg-[#FAFAFA] border border-[#E0E0E0] rounded-[14px] focus:outline-none focus:border-[#E8445A]"
                />
              </div>
            </div>

            {/* 3. @user name */}
            <div>
              <label className="block text-[12px] font-medium text-[#6B7280] mb-1">
                Username
              </label>
              <div className="relative">
                <AtSign className="w-4 h-4 text-[#9E9E9E] absolute left-3.5 top-1/2 -translate-y-1/2" />
                <input
                  type="text"
                  value={username}
                  onChange={(e) => {
                    setUsernameEdited(true);
                    setUsername(e.target.value.replace(/^@+/, '').replace(/\s+/g, '_'));
                  }}
                  placeholder="arjun_sharma"
                  className="w-full pl-10 pr-4 py-2.5 text-[14px] bg-[#FAFAFA] border border-[#E0E0E0] rounded-[14px] focus:outline-none focus:border-[#E8445A]"
                />
              </div>
            </div>

            {/* 4. DOB */}
            <div>
              <label className="block text-[12px] font-medium text-[#6B7280] mb-1">
                Date of Birth
              </label>
              <div className="relative">
                <Calendar className="w-4 h-4 text-[#9E9E9E] absolute left-3.5 top-1/2 -translate-y-1/2 pointer-events-none" />
                <input
                  type="date"
                  value={dob}
                  max={maxDob}
                  onChange={(e) => setDob(e.target.value)}
                  className="w-full pl-10 pr-4 py-2.5 text-[14px] bg-[#FAFAFA] border border-[#E0E0E0] rounded-[14px] focus:outline-none focus:border-[#E8445A]"
                />
              </div>
            </div>

            {/* 5. Gender */}
            <div>
              <label className="block text-[12px] font-medium text-[#6B7280] mb-1.5">
                Gender
              </label>
              <div className="grid grid-cols-2 gap-2">
                {GENDER_OPTIONS.map((opt) => {
                  const active = gender === opt.value;
                  return (
                    <button
                      key={opt.value}
                      type="button"
                      onClick={() => setGender(opt.value)}
                      className={`min-h-[42px] px-3 py-2 rounded-[12px] text-[13px] font-semibold border flex items-center justify-center gap-1.5 transition-colors cursor-pointer ${
                        active
                          ? 'bg-[#E8445A] border-[#E8445A] text-white'
                          : 'bg-[#FAFAFA] border-[#E0E0E0] text-[#4B5563] hover:border-[#E8445A]/50'
                      }`}
                    >
                      {active && <Check className="w-3.5 h-3.5" />}
                      <span>{opt.label}</span>
                    </button>
                  );
                })}
              </div>
            </div>

            {/* 6. Status */}
            <div>
              <label className="block text-[12px] font-medium text-[#6B7280] mb-1">
                Status
              </label>
              <div className="relative">
                <Smile className="w-4 h-4 text-[#9E9E9E] absolute left-3.5 top-1/2 -translate-y-1/2" />
                <input
                  type="text"
                  value={statusLine}
                  onChange={(e) => setStatusLine(e.target.value)}
                  placeholder="💕 Living our love story"
                  className="w-full pl-10 pr-4 py-2.5 text-[14px] bg-[#FAFAFA] border border-[#E0E0E0] rounded-[14px] focus:outline-none focus:border-[#E8445A]"
                />
              </div>
              <div className="flex flex-wrap gap-1.5 mt-2">
                {STATUS_PRESETS.map((preset) => (
                  <button
                    key={preset}
                    type="button"
                    onClick={() => setStatusLine(preset)}
                    className={`px-2.5 py-1 rounded-lg text-[11.5px] font-medium border cursor-pointer transition-colors ${
                      statusLine === preset
                        ? 'bg-[#E8445A]/10 border-[#E8445A]/40 text-[#E8445A]'
                        : 'bg-[#FAFAFA] border-[#E5E7EB] text-[#6B7280] hover:text-[#1A1A2E]'
                    }`}
                  >
                    {preset}
                  </button>
                ))}
              </div>
            </div>

            {profileError && (
              <div className="flex items-center gap-2 px-3 py-2.5 rounded-[10px] bg-[#E74C3C]/10 border border-[#E74C3C]/30 text-[#E74C3C] text-[12px] font-medium">
                <AlertCircle className="w-4 h-4 shrink-0" />
                <span>{profileError}</span>
              </div>
            )}

            <button
              type="submit"
              disabled={isSavingProfile}
              className="w-full min-h-[48px] py-3.5 rounded-[14px] bg-[#E8445A] hover:bg-[#d6384d] disabled:opacity-60 text-white text-[15px] font-semibold transition-colors cursor-pointer"
            >
              {isSavingProfile ? 'Saving Profile...' : 'Continue'}
            </button>
          </form>
        )}
      </div>
    </div>
  );
};
