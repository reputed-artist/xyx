import React, { useState } from 'react';
import {
  AlertCircle,
  AtSign,
  Check,
  Copy,
  Eye,
  EyeOff,
  Heart,
  Info,
  Lock,
  Mail,
  Smile,
  User,
} from 'lucide-react';
import { useApp } from '../context/AppContext';
import { UserProfile } from '../types';

export const AuthScreen: React.FC = () => {
  const { signIn, signUp, bypassLogin, showToast } = useApp();
  const [tab, setTab] = useState<'signin' | 'signup'>('signin');

  // Sign In state
  const [loginEmail, setLoginEmail] = useState('');
  const [loginPassword, setLoginPassword] = useState('');
  const [showLoginPw, setShowLoginPw] = useState(false);
  const [rememberMe, setRememberMe] = useState(false);
  const [loginError, setLoginError] = useState<string | null>(null);
  const [isLoggingIn, setIsLoggingIn] = useState(false);

  // Sign Up state
  const [name, setName] = useState('');
  const [username, setUsername] = useState('');
  const [signupEmail, setSignupEmail] = useState('');
  const [gender, setGender] = useState<UserProfile['gender']>('male');
  const [statusLine, setStatusLine] = useState('💕 Living our love story');
  const [signupPw, setSignupPw] = useState('');
  const [confirmPw, setConfirmPw] = useState('');
  const [showSignupPw, setShowSignupPw] = useState(false);
  const [showConfirmPw, setShowConfirmPw] = useState(false);
  const [agreedTerms, setAgreedTerms] = useState(false);
  const [signupError, setSignupError] = useState<string | null>(null);
  const [isSigningUp, setIsSigningUp] = useState(false);

  const handleCopy = (value: string, label: string) => {
    navigator.clipboard?.writeText(value).catch(() => {});
    showToast(`${label} copied!`, 'success');
  };

  const fillDemo = () => {
    setLoginEmail('arjun@couplemadness.app');
    setLoginPassword('LoveU2025!');
    setLoginError(null);
  };

  const handleLoginSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoginError(null);
    if (!loginEmail.trim() || !loginEmail.includes('@')) {
      setLoginError('Enter a valid email address');
      return;
    }
    if (loginPassword.length < 6) {
      setLoginError('Password must be at least 6 characters');
      return;
    }
    setIsLoggingIn(true);
    const res = await signIn(loginEmail, loginPassword);
    setIsLoggingIn(false);
    if (!res.ok) {
      setLoginError(res.error || 'Login failed');
    }
  };

  const handleSignupSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setSignupError(null);
    if (name.trim().length < 2) {
      setSignupError('Name must be at least 2 characters');
      return;
    }
    if (!/^[a-zA-Z0-9_]{3,}$/.test(username.trim())) {
      setSignupError('Username must be 3+ chars (letters, numbers, underscores)');
      return;
    }
    if (!signupEmail.includes('@')) {
      setSignupError('Enter a valid email address');
      return;
    }
    if (signupPw.length < 8) {
      setSignupError('Password must be at least 8 characters');
      return;
    }
    if (signupPw !== confirmPw) {
      setSignupError('Passwords do not match');
      return;
    }
    if (!agreedTerms) {
      setSignupError('Please agree to the Terms of Service to continue');
      return;
    }
    setIsSigningUp(true);
    await signUp({
      displayName: name,
      username,
      email: signupEmail,
      gender,
      statusLine,
    });
    setIsSigningUp(false);
  };

  return (
    <div className="min-h-screen bg-[#FDF8F8] flex items-center justify-center px-5 py-8">
      <div className="w-full max-w-[460px] md:bg-white md:p-8 md:rounded-3xl md:shadow-[0_8px_32px_rgba(0,0,0,0.08)]">
        {/* Animated Organic Blob Logo */}
        <div className="flex flex-col items-center text-center mb-7">
          <div className="relative w-24 h-24 flex items-center justify-center mb-4">
            <div className="absolute inset-0 bg-[#E8445A] animate-blob shadow-lg shadow-[#E8445A]/30" />
            <Heart className="relative w-11 h-11 text-white" fill="currentColor" />
          </div>
          <h1 className="text-[26px] font-extrabold text-[#1A1A2E] tracking-tight">
            CoupleMadness
          </h1>
          <p className="text-[14px] text-[#6B7280] mt-1">
            Your shared love story, every day
          </p>
        </div>

        {/* Sign In / Sign Up Tab Toggle */}
        <div className="h-12 bg-[#F5F5F5] rounded-[14px] p-1 grid grid-cols-2 mb-6">
          <button
            type="button"
            onClick={() => setTab('signin')}
            className={`rounded-[11px] text-[14px] transition-all cursor-pointer ${
              tab === 'signin'
                ? 'bg-[#E8445A] text-white font-semibold shadow-[0_2px_8px_rgba(232,68,90,0.3)]'
                : 'text-[#6B7280] font-medium hover:text-[#1A1A2E]'
            }`}
          >
            Sign In
          </button>
          <button
            type="button"
            onClick={() => setTab('signup')}
            className={`rounded-[11px] text-[14px] transition-all cursor-pointer ${
              tab === 'signup'
                ? 'bg-[#E8445A] text-white font-semibold shadow-[0_2px_8px_rgba(232,68,90,0.3)]'
                : 'text-[#6B7280] font-medium hover:text-[#1A1A2E]'
            }`}
          >
            Sign Up
          </button>
        </div>

        {tab === 'signin' ? (
          <form onSubmit={handleLoginSubmit} className="space-y-4">
            <div>
              <label className="block text-[12px] font-medium text-[#9E9E9E] mb-1.5">
                Email address
              </label>
              <div className="relative">
                <Mail className="w-4 h-4 text-[#9E9E9E] absolute left-3.5 top-1/2 -translate-y-1/2" />
                <input
                  type="email"
                  value={loginEmail}
                  onChange={(e) => setLoginEmail(e.target.value)}
                  placeholder="arjun@couplemadness.app"
                  className="w-full pl-10 pr-4 py-3 text-[14px] bg-[#FAFAFA] border border-[#E0E0E0] rounded-[14px] focus:outline-none focus:border-[#E8445A] focus:ring-2 focus:ring-[#E8445A]/15"
                />
              </div>
            </div>

            <div>
              <label className="block text-[12px] font-medium text-[#9E9E9E] mb-1.5">
                Password
              </label>
              <div className="relative">
                <Lock className="w-4 h-4 text-[#9E9E9E] absolute left-3.5 top-1/2 -translate-y-1/2" />
                <input
                  type={showLoginPw ? 'text' : 'password'}
                  value={loginPassword}
                  onChange={(e) => setLoginPassword(e.target.value)}
                  placeholder="••••••••"
                  className="w-full pl-10 pr-10 py-3 text-[14px] bg-[#FAFAFA] border border-[#E0E0E0] rounded-[14px] focus:outline-none focus:border-[#E8445A] focus:ring-2 focus:ring-[#E8445A]/15"
                />
                <button
                  type="button"
                  onClick={() => setShowLoginPw((v) => !v)}
                  className="absolute right-3 top-1/2 -translate-y-1/2 text-[#9E9E9E] hover:text-[#6B7280] cursor-pointer"
                >
                  {showLoginPw ? <EyeOff className="w-4 h-4" /> : <Eye className="w-4 h-4" />}
                </button>
              </div>
            </div>

            <div className="flex items-center justify-between text-[13px]">
              <label className="flex items-center gap-2 cursor-pointer text-[#6B7280]">
                <input
                  type="checkbox"
                  checked={rememberMe}
                  onChange={(e) => setRememberMe(e.target.checked)}
                  className="w-4 h-4 accent-[#E8445A] rounded"
                />
                Remember me
              </label>
              <button
                type="button"
                onClick={() => showToast('Password reset link sent to your email!', 'info')}
                className="text-[#E8445A] font-semibold hover:underline cursor-pointer"
              >
                Forgot password?
              </button>
            </div>

            {loginError && (
              <div className="flex items-center gap-2 px-3 py-2.5 rounded-[10px] bg-[#E74C3C]/10 border border-[#E74C3C]/30 text-[#E74C3C] text-[12px] font-medium">
                <AlertCircle className="w-4 h-4 shrink-0" />
                <span>{loginError}</span>
              </div>
            )}

            <button
              type="submit"
              disabled={isLoggingIn}
              className="w-full py-3.5 rounded-[14px] bg-[#E8445A] hover:bg-[#d6384d] disabled:opacity-60 text-white text-[15px] font-semibold transition-colors cursor-pointer"
            >
              {isLoggingIn ? 'Signing in...' : 'Sign In'}
            </button>
          </form>
        ) : (
          <form onSubmit={handleSignupSubmit} className="space-y-3.5">
            <div>
              <label className="block text-[12px] font-medium text-[#9E9E9E] mb-1">
                Your name
              </label>
              <div className="relative">
                <User className="w-4 h-4 text-[#9E9E9E] absolute left-3.5 top-1/2 -translate-y-1/2" />
                <input
                  type="text"
                  value={name}
                  onChange={(e) => setName(e.target.value)}
                  placeholder="Arjun Sharma"
                  className="w-full pl-10 pr-4 py-2.5 text-[14px] bg-[#FAFAFA] border border-[#E0E0E0] rounded-[14px] focus:outline-none focus:border-[#E8445A]"
                />
              </div>
            </div>

            <div>
              <label className="block text-[12px] font-medium text-[#9E9E9E] mb-1">
                Username
              </label>
              <div className="relative">
                <AtSign className="w-4 h-4 text-[#9E9E9E] absolute left-3.5 top-1/2 -translate-y-1/2" />
                <input
                  type="text"
                  value={username}
                  onChange={(e) => setUsername(e.target.value)}
                  placeholder="arjun_sharma"
                  className="w-full pl-10 pr-4 py-2.5 text-[14px] bg-[#FAFAFA] border border-[#E0E0E0] rounded-[14px] focus:outline-none focus:border-[#E8445A]"
                />
              </div>
            </div>

            <div>
              <label className="block text-[12px] font-medium text-[#9E9E9E] mb-1">
                Email address
              </label>
              <div className="relative">
                <Mail className="w-4 h-4 text-[#9E9E9E] absolute left-3.5 top-1/2 -translate-y-1/2" />
                <input
                  type="email"
                  value={signupEmail}
                  onChange={(e) => setSignupEmail(e.target.value)}
                  placeholder="you@example.com"
                  className="w-full pl-10 pr-4 py-2.5 text-[14px] bg-[#FAFAFA] border border-[#E0E0E0] rounded-[14px] focus:outline-none focus:border-[#E8445A]"
                />
              </div>
            </div>

            <div>
              <label className="block text-[12px] font-medium text-[#9E9E9E] mb-1">
                Gender
              </label>
              <select
                value={gender}
                onChange={(e) => setGender(e.target.value as UserProfile['gender'])}
                className="w-full px-3.5 py-2.5 text-[14px] bg-[#FAFAFA] border border-[#E0E0E0] rounded-[14px] focus:outline-none focus:border-[#E8445A]"
              >
                <option value="male">Male</option>
                <option value="female">Female</option>
                <option value="non-binary">Non-binary</option>
                <option value="prefer-not-to-say">Prefer not to say</option>
              </select>
            </div>

            <div>
              <label className="block text-[12px] font-medium text-[#9E9E9E] mb-1">
                Status line (optional)
              </label>
              <div className="relative">
                <Smile className="w-4 h-4 text-[#9E9E9E] absolute left-3.5 top-1/2 -translate-y-1/2" />
                <input
                  type="text"
                  value={statusLine}
                  onChange={(e) => setStatusLine(e.target.value)}
                  className="w-full pl-10 pr-4 py-2.5 text-[14px] bg-[#FAFAFA] border border-[#E0E0E0] rounded-[14px] focus:outline-none focus:border-[#E8445A]"
                />
              </div>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
              <div>
                <label className="block text-[12px] font-medium text-[#9E9E9E] mb-1">
                  Create password
                </label>
                <div className="relative">
                  <Lock className="w-4 h-4 text-[#9E9E9E] absolute left-3 top-1/2 -translate-y-1/2" />
                  <input
                    type={showSignupPw ? 'text' : 'password'}
                    value={signupPw}
                    onChange={(e) => setSignupPw(e.target.value)}
                    placeholder="8+ chars"
                    className="w-full pl-9 pr-8 py-2.5 text-[13px] bg-[#FAFAFA] border border-[#E0E0E0] rounded-[14px] focus:outline-none focus:border-[#E8445A]"
                  />
                  <button
                    type="button"
                    onClick={() => setShowSignupPw((v) => !v)}
                    className="absolute right-2.5 top-1/2 -translate-y-1/2 text-[#9E9E9E] cursor-pointer"
                  >
                    {showSignupPw ? <EyeOff className="w-4 h-4" /> : <Eye className="w-4 h-4" />}
                  </button>
                </div>
              </div>
              <div>
                <label className="block text-[12px] font-medium text-[#9E9E9E] mb-1">
                  Confirm password
                </label>
                <div className="relative">
                  <Lock className="w-4 h-4 text-[#9E9E9E] absolute left-3 top-1/2 -translate-y-1/2" />
                  <input
                    type={showConfirmPw ? 'text' : 'password'}
                    value={confirmPw}
                    onChange={(e) => setConfirmPw(e.target.value)}
                    placeholder="Repeat"
                    className="w-full pl-9 pr-8 py-2.5 text-[13px] bg-[#FAFAFA] border border-[#E0E0E0] rounded-[14px] focus:outline-none focus:border-[#E8445A]"
                  />
                  <button
                    type="button"
                    onClick={() => setShowConfirmPw((v) => !v)}
                    className="absolute right-2.5 top-1/2 -translate-y-1/2 text-[#9E9E9E] cursor-pointer"
                  >
                    {showConfirmPw ? <EyeOff className="w-4 h-4" /> : <Eye className="w-4 h-4" />}
                  </button>
                </div>
              </div>
            </div>

            <label className="flex items-start gap-2.5 text-[12px] text-[#6B7280] cursor-pointer pt-1">
              <button
                type="button"
                onClick={() => setAgreedTerms((v) => !v)}
                className={`mt-0.5 w-4 h-4 rounded flex items-center justify-center border shrink-0 cursor-pointer ${
                  agreedTerms
                    ? 'bg-[#E8445A] border-[#E8445A] text-white'
                    : 'border-[#9E9E9E] bg-white'
                }`}
              >
                {agreedTerms && <Check className="w-3 h-3" />}
              </button>
              <span>
                I agree to the{' '}
                <span className="text-[#E8445A] font-semibold underline">Terms of Service</span> and{' '}
                <span className="text-[#E8445A] font-semibold underline">Privacy Policy</span>
              </span>
            </label>

            {signupError && (
              <div className="flex items-center gap-2 px-3 py-2.5 rounded-[10px] bg-[#E74C3C]/10 border border-[#E74C3C]/30 text-[#E74C3C] text-[12px] font-medium">
                <AlertCircle className="w-4 h-4 shrink-0" />
                <span>{signupError}</span>
              </div>
            )}

            <button
              type="submit"
              disabled={isSigningUp}
              className="w-full py-3.5 rounded-[14px] bg-[#E8445A] hover:bg-[#d6384d] disabled:opacity-60 text-white text-[15px] font-semibold transition-colors cursor-pointer"
            >
              {isSigningUp ? 'Creating Account...' : 'Create Account'}
            </button>
          </form>
        )}

        {/* Demo Credentials Card */}
        <div className="mt-6 p-4 rounded-[14px] bg-[#9B59B6]/[0.06] border border-[#9B59B6]/20">
          <div className="flex items-center justify-between mb-2.5">
            <div className="flex items-center gap-1.5 text-[#9B59B6] font-bold text-[13px]">
              <Info className="w-4 h-4" />
              <span>Demo Account</span>
            </div>
            {tab === 'signin' && (
              <button
                type="button"
                onClick={fillDemo}
                className="text-[11px] font-semibold text-[#9B59B6] hover:underline cursor-pointer"
              >
                Use Demo Account
              </button>
            )}
          </div>
          <div className="space-y-1.5 text-[12px]">
            <div className="flex items-center">
              <span className="w-16 text-[#9E9E9E] font-medium">Email</span>
              <span className="flex-1 font-mono font-semibold text-[#1A1A2E] truncate">
                arjun@couplemadness.app
              </span>
              <button
                type="button"
                onClick={() => handleCopy('arjun@couplemadness.app', 'Email')}
                className="p-1 text-[#9B59B6] hover:bg-[#9B59B6]/10 rounded cursor-pointer"
              >
                <Copy className="w-3.5 h-3.5" />
              </button>
            </div>
            <div className="flex items-center">
              <span className="w-16 text-[#9E9E9E] font-medium">Password</span>
              <span className="flex-1 font-mono font-semibold text-[#1A1A2E] truncate">
                LoveU2025!
              </span>
              <button
                type="button"
                onClick={() => handleCopy('LoveU2025!', 'Password')}
                className="p-1 text-[#9B59B6] hover:bg-[#9B59B6]/10 rounded cursor-pointer"
              >
                <Copy className="w-3.5 h-3.5" />
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};
