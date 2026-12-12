import React, { useEffect, useRef, useState } from 'react';
import { ArrowLeft, Phone, Send, Video } from 'lucide-react';
import { useApp } from '../context/AppContext';
import { PARTNER_INFO } from '../data/mockData';
import { CallMode, LiveKitCallModal } from '../components/LiveKitCallModal';

export const ChatScreen: React.FC = () => {
  const { messages, sendMessage, connectedPartnerName, activeRole, user, navigate } = useApp();
  const [draft, setDraft] = useState('');
  const [activeCallMode, setActiveCallMode] = useState<CallMode | null>(null);
  const bottomRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    bottomRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [messages.length]);

  const handleSend = (e: React.FormEvent) => {
    e.preventDefault();
    if (!draft.trim()) return;
    sendMessage(draft);
    setDraft('');
  };

  const todayFormatted = new Date().toLocaleDateString('en-US', {
    month: 'long',
    day: 'numeric',
    year: 'numeric',
  });

  const participantName =
    activeRole === 'female' ? connectedPartnerName : user.displayName;
  const participantIdentity =
    activeRole === 'female' ? 'partner-female' : user.id || 'partner-male';

  return (
    <div className="min-h-screen bg-[#FDF8F8] flex flex-col md:pl-22">
      {/* Header */}
      <header className="sticky top-0 z-20 bg-[#E8445A] text-white shadow-sm">
        <div className="max-w-4xl mx-auto h-14 px-3 flex items-center gap-3">
          <button
            type="button"
            onClick={() => navigate('home')}
            className="w-9 h-9 rounded-full flex items-center justify-center hover:bg-white/15 cursor-pointer"
          >
            <ArrowLeft className="w-5 h-5" />
          </button>

          <div className="relative">
            <img
              src={PARTNER_INFO.avatarUrl}
              alt={connectedPartnerName}
              className="w-9 h-9 rounded-full object-cover"
            />
            <span className="absolute bottom-0 right-0 w-3 h-3 rounded-full bg-[#27AE60] border-2 border-white" />
          </div>

          <div className="flex-1 min-w-0">
            <h1 className="text-[16px] font-bold leading-tight truncate">
              {connectedPartnerName}
            </h1>
            <p className="text-[12px] text-white/80 leading-tight">Active now</p>
          </div>

          <div className="flex items-center gap-1.5">
            <button
              type="button"
              onClick={() => setActiveCallMode('audio')}
              aria-label="Start LiveKit voice call"
              title="Voice call"
              className="w-9 h-9 rounded-full bg-white/15 hover:bg-white/25 flex items-center justify-center transition-colors cursor-pointer"
            >
              <Phone className="w-4 h-4" />
            </button>
            <button
              type="button"
              onClick={() => setActiveCallMode('video')}
              aria-label="Start LiveKit video call"
              title="Video call"
              className="w-9 h-9 rounded-full bg-white/15 hover:bg-white/25 flex items-center justify-center transition-colors cursor-pointer"
            >
              <Video className="w-4 h-4" />
            </button>
          </div>
        </div>
      </header>

      {/* Messages */}
      <main className="flex-1 max-w-4xl w-full mx-auto px-4 py-4 flex flex-col">
        <div className="flex justify-center mb-4">
          <span className="px-3 py-1 rounded-xl bg-gray-200/80 text-[12px] font-medium text-[#6B7280]">
            {todayFormatted}
          </span>
        </div>

        <div className="flex-1 space-y-3">
          {messages.map((msg) => {
            const isYou = msg.sender === 'you';
            return (
              <div
                key={msg.id}
                className={`flex ${isYou ? 'justify-end' : 'justify-start'}`}
              >
                <div
                  className={`max-w-[78%] sm:max-w-[65%] px-3.5 py-2.5 rounded-2xl ${
                    isYou
                      ? 'bg-[#E8445A] text-white'
                      : 'bg-[#9B59B6]/20 text-[#1A1A2E]'
                  }`}
                >
                  <p className="text-[14px] font-medium leading-snug">{msg.text}</p>
                  <p
                    className={`text-[10px] mt-1 ${
                      isYou ? 'text-white/75 text-right' : 'text-[#9E9E9E]'
                    }`}
                  >
                    {msg.timestamp}
                  </p>
                </div>
              </div>
            );
          })}
          <div ref={bottomRef} />
        </div>
      </main>

      {/* Composer */}
      <div className="sticky bottom-0 bg-white border-t border-gray-200 px-4 py-3 pb-5 md:pb-3">
        <form
          onSubmit={handleSend}
          className="max-w-4xl mx-auto flex items-center gap-2.5"
        >
          <input
            type="text"
            value={draft}
            onChange={(e) => setDraft(e.target.value)}
            placeholder="Type a message..."
            className="flex-1 px-4 py-3 rounded-full bg-gray-100 text-[14px] focus:outline-none focus:ring-2 focus:ring-[#E8445A]/20"
          />
          <button
            type="submit"
            aria-label="Send message"
            className="w-11 h-11 rounded-full bg-[#E8445A] hover:bg-[#d6384d] text-white flex items-center justify-center shrink-0 transition-colors cursor-pointer"
          >
            <Send className="w-5 h-5" />
          </button>
        </form>
      </div>

      {activeCallMode && (
        <LiveKitCallModal
          mode={activeCallMode}
          partnerName={connectedPartnerName}
          partnerAvatarUrl={PARTNER_INFO.avatarUrl}
          participantName={participantName}
          participantIdentity={participantIdentity}
          roomName="couplemadness-chat-room"
          onClose={(summary) => {
            if (summary) {
              sendMessage(summary);
            }
            setActiveCallMode(null);
          }}
        />
      )}
    </div>
  );
};
