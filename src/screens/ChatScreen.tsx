import React, { useEffect, useRef, useState } from 'react';
import {
  ArrowLeft,
  Camera,
  Check,
  CheckCheck,
  FileText,
  Image as ImageIcon,
  Mic,
  Music,
  Paperclip,
  Phone,
  Search,
  Send,
  Square,
  Trash2,
  UserCheck,
  Video,
  X,
} from 'lucide-react';
import { useApp } from '../context/AppContext';
import { PARTNER_INFO } from '../data/mockData';
import { CallMode, LiveKitCallModal } from '../components/LiveKitCallModal';
import { ChatAttachment, ChatMessageStatus } from '../types';

interface DeviceContactItem {
  name: string;
  phone: string;
}

function parseVCardContacts(raw: string): DeviceContactItem[] {
  const unfolded = raw.replace(/\r\n[ \t]/g, '').replace(/\n[ \t]/g, '');
  const cards = unfolded.split(/BEGIN:VCARD/i).slice(1);
  const items: DeviceContactItem[] = [];
  const seen = new Set<string>();

  for (const card of cards) {
    const lines = card.split(/\r?\n/);
    let name = '';
    const phones: string[] = [];
    for (const line of lines) {
      const colonIdx = line.indexOf(':');
      if (colonIdx === -1) continue;
      const key = line.slice(0, colonIdx).toUpperCase();
      const value = line.slice(colonIdx + 1).trim();
      if (!value) continue;
      if (key === 'FN' || key.startsWith('FN;')) {
        name = value;
      } else if (!name && (key === 'N' || key.startsWith('N;'))) {
        name = value
          .split(';')
          .filter(Boolean)
          .reverse()
          .join(' ')
          .trim();
      } else if (key === 'TEL' || key.startsWith('TEL;')) {
        phones.push(value);
      }
    }
    const phone = phones[0]?.trim();
    if (!phone) continue;
    const normPhone = phone.replace(/[^0-9+]/g, '');
    const displayName = name.trim();
    const normName = displayName.replace(/[^0-9+]/g, '');
    const hasLetter = /\p{L}/u.test(displayName);
    if (!displayName || (normName && normName === normPhone) || (!hasLetter && /\d/.test(displayName))) {
      continue;
    }
    const dedupeKey = `${displayName.toLowerCase()}|${normPhone}`;
    if (!seen.has(dedupeKey)) {
      seen.add(dedupeKey);
      items.push({ name: displayName, phone });
    }
  }

  return items.sort((a, b) => a.name.localeCompare(b.name));
}

function getLocalDateKey(iso: string): string {
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return 'unknown';
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(
    d.getDate()
  ).padStart(2, '0')}`;
}

function formatDateRecordLabel(iso: string): string {
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return 'Recent';
  const now = new Date();
  const key = getLocalDateKey(iso);
  const todayKey = getLocalDateKey(now.toISOString());
  const yesterday = new Date(now);
  yesterday.setDate(now.getDate() - 1);
  const yesterdayKey = getLocalDateKey(yesterday.toISOString());

  const datePart = d.toLocaleDateString('en-GB', {
    day: 'numeric',
    month: 'short',
    ...(d.getFullYear() !== now.getFullYear() ? { year: 'numeric' } : {}),
  });

  if (key === todayKey) return `Today · ${datePart}`;
  if (key === yesterdayKey) return `Yesterday · ${datePart}`;
  return datePart;
}

function formatDuration(secs: number): string {
  const m = Math.floor(secs / 60);
  const s = secs % 60;
  return `${m}:${String(s).padStart(2, '0')}`;
}

function formatFileSize(bytes: number): string {
  if (bytes < 1024) return `${bytes} B`;
  if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(0)} KB`;
  return `${(bytes / (1024 * 1024)).toFixed(1)} MB`;
}

function MessageTicks({ status }: { status?: ChatMessageStatus }) {
  if (status === 'read') {
    return (
      <span
        title="Read"
        aria-label="Read"
        className="inline-flex items-center px-1 py-0.5 rounded-full bg-white/90"
      >
        <CheckCheck className="w-3.5 h-3.5 text-[#0284C7]" strokeWidth={2.5} />
      </span>
    );
  }
  if (status === 'delivered') {
    return (
      <span
        title="Delivered"
        aria-label="Delivered"
        className="inline-flex items-center px-1 py-0.5 rounded-full bg-white/90"
      >
        <CheckCheck className="w-3.5 h-3.5 text-[#111827]" strokeWidth={2.5} />
      </span>
    );
  }
  return (
    <span
      title="Sent"
      aria-label="Sent"
      className="inline-flex items-center px-1 py-0.5 rounded-full bg-white/90"
    >
      <Check className="w-3.5 h-3.5 text-[#111827]" strokeWidth={2.5} />
    </span>
  );
}

export const ChatScreen: React.FC = () => {
  const { messages, sendMessage, connectedPartnerName, activeRole, user, navigate } = useApp();
  const [draft, setDraft] = useState('');
  const [activeCallMode, setActiveCallMode] = useState<CallMode | null>(null);
  const [showAttachMenu, setShowAttachMenu] = useState(false);

  // Camera modal state
  const [showCameraModal, setShowCameraModal] = useState(false);
  const [cameraError, setCameraError] = useState<string | null>(null);
  const cameraVideoRef = useRef<HTMLVideoElement | null>(null);
  const cameraStreamRef = useRef<MediaStream | null>(null);

  // Contact modal
  const [showContactModal, setShowContactModal] = useState(false);
  const [deviceContacts, setDeviceContacts] = useState<DeviceContactItem[]>([]);
  const [contactSearch, setContactSearch] = useState('');
  const [contactLoading, setContactLoading] = useState(false);
  const [contactNotice, setContactNotice] = useState<string | null>(null);

  // Voice Recording state
  const [isRecordingVoice, setIsRecordingVoice] = useState(false);
  const [recordingSec, setRecordingSec] = useState(0);
  const recordingTimerRef = useRef<number | null>(null);
  const mediaRecorderRef = useRef<MediaRecorder | null>(null);
  const audioChunksRef = useRef<Blob[]>([]);
  const voiceStreamRef = useRef<MediaStream | null>(null);

  // Hidden file inputs
  const cameraFileInputRef = useRef<HTMLInputElement | null>(null);
  const mediaFileInputRef = useRef<HTMLInputElement | null>(null);
  const docFileInputRef = useRef<HTMLInputElement | null>(null);
  const musicFileInputRef = useRef<HTMLInputElement | null>(null);
  const vcfFileInputRef = useRef<HTMLInputElement | null>(null);
  const bottomRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    bottomRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [messages.length]);

  useEffect(() => {
    return () => {
      if (recordingTimerRef.current) window.clearInterval(recordingTimerRef.current);
      voiceStreamRef.current?.getTracks().forEach((t) => t.stop());
      cameraStreamRef.current?.getTracks().forEach((t) => t.stop());
    };
  }, []);

  const handleSend = (e: React.FormEvent) => {
    e.preventDefault();
    if (!draft.trim()) return;
    sendMessage(draft);
    setDraft('');
  };

  const participantName =
    activeRole === 'female' ? connectedPartnerName : user.displayName;
  const participantIdentity =
    activeRole === 'female' ? 'partner-female' : user.id || 'partner-male';

  // Camera Modal stream lifecycle
  const openCamera = async () => {
    setShowAttachMenu(false);
    setCameraError(null);
    setShowCameraModal(true);
    try {
      const stream = await navigator.mediaDevices.getUserMedia({ video: true });
      cameraStreamRef.current = stream;
      window.setTimeout(() => {
        if (cameraVideoRef.current) {
          cameraVideoRef.current.srcObject = stream;
        }
      }, 60);
    } catch {
      setCameraError('Live camera preview unavailable — you can still select or take a photo below.');
    }
  };

  const closeCamera = () => {
    cameraStreamRef.current?.getTracks().forEach((t) => t.stop());
    cameraStreamRef.current = null;
    setShowCameraModal(false);
  };

  const captureCameraPhoto = () => {
    const video = cameraVideoRef.current;
    if (!video || !video.videoWidth) {
      cameraFileInputRef.current?.click();
      return;
    }
    const canvas = document.createElement('canvas');
    canvas.width = video.videoWidth;
    canvas.height = video.videoHeight;
    const ctx = canvas.getContext('2d');
    if (ctx) {
      ctx.drawImage(video, 0, 0, canvas.width, canvas.height);
      const dataUrl = canvas.toDataURL('image/jpeg', 0.85);
      sendMessage('📷 Camera photo', {
        attachment: {
          type: 'image',
          title: 'Camera Snapshot',
          subtitle: 'Captured just now',
          url: dataUrl,
        },
      });
    }
    closeCamera();
  };

  const handleMediaFileSelected = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    const objectUrl = URL.createObjectURL(file);
    const isVideo = file.type.startsWith('video/');
    sendMessage(isVideo ? `🎬 ${file.name}` : '', {
      attachment: {
        type: isVideo ? 'video' : 'image',
        title: file.name,
        subtitle: `${(file.size / (1024 * 1024)).toFixed(1)} MB`,
        url: objectUrl,
      },
    });
    e.target.value = '';
    setShowAttachMenu(false);
    setShowCameraModal(false);
  };

  const handleMusicFileSelected = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    const objectUrl = URL.createObjectURL(file);
    sendMessage(`🎵 ${file.name}`, {
      attachment: {
        type: 'music',
        title: file.name,
        subtitle: `Audio · ${formatFileSize(file.size)}`,
        url: objectUrl,
      },
    });
    e.target.value = '';
    setShowAttachMenu(false);
  };

  const handleDocumentFileSelected = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    const objectUrl = URL.createObjectURL(file);
    const ext = file.name.includes('.')
      ? file.name.split('.').pop()?.toUpperCase() || 'FILE'
      : 'FILE';
    const isAudio =
      file.type.startsWith('audio/') ||
      ['MP3', 'WAV', 'M4A', 'AAC', 'OGG', 'FLAC'].includes(ext);

    if (isAudio) {
      sendMessage(`🎵 ${file.name}`, {
        attachment: {
          type: 'music',
          title: file.name,
          subtitle: `Audio · ${formatFileSize(file.size)}`,
          url: objectUrl,
        },
      });
    } else {
      sendMessage(`📄 ${file.name}`, {
        attachment: {
          type: 'document',
          title: file.name,
          subtitle: `${ext} · ${formatFileSize(file.size)}`,
          url: objectUrl,
        },
      });
    }
    e.target.value = '';
    setShowAttachMenu(false);
  };

  const loadDeviceContacts = async () => {
    const contactApi = (
      navigator as Navigator & {
        contacts?: {
          select: (
            props: string[],
            opts?: { multiple?: boolean }
          ) => Promise<Array<{ name?: string[]; tel?: string[] }>>;
        };
      }
    ).contacts;

    let inIframe = false;
    try {
      inIframe = window.self !== window.top;
    } catch {
      inIframe = true;
    }

    if (inIframe || !contactApi || typeof contactApi.select !== 'function') {
      setContactLoading(false);
      setContactNotice(
        inIframe
          ? 'Browser contact access cannot open inside an embedded preview. Import a .vcf contacts file exported from your phone or open the app in a new tab.'
          : 'Direct device contact picker is unavailable in this browser. Import a .vcf contacts file exported from your phone.'
      );
      return;
    }

    setContactLoading(true);
    setContactNotice(null);
    let timeoutId: number | undefined;
    try {
      const picked = await Promise.race([
        contactApi.select(['name', 'tel'], { multiple: true }),
        new Promise<never>((_, reject) => {
          timeoutId = window.setTimeout(() => reject(new Error('timeout')), 12000);
        }),
      ]);
      const parsed: DeviceContactItem[] = [];
      const seen = new Set<string>();
      for (const entry of picked) {
        const phone = entry.tel?.[0]?.trim() || '';
        const name = entry.name?.[0]?.trim() || '';
        if (!phone || !name) continue;
        const normPhone = phone.replace(/[^0-9+]/g, '');
        const normName = name.replace(/[^0-9+]/g, '');
        const hasLetter = /\p{L}/u.test(name);
        if ((normName && normName === normPhone) || (!hasLetter && /\d/.test(name))) {
          continue;
        }
        const key = `${name.toLowerCase()}|${normPhone}`;
        if (!seen.has(key)) {
          seen.add(key);
          parsed.push({ name, phone });
        }
      }
      if (parsed.length > 0) {
        setDeviceContacts((prev) => {
          const merged = [...parsed, ...prev];
          const unique: DeviceContactItem[] = [];
          const keys = new Set<string>();
          for (const item of merged) {
            const k = `${item.name.toLowerCase()}|${item.phone.replace(/[^0-9+]/g, '')}`;
            if (!keys.has(k)) {
              keys.add(k);
              unique.push(item);
            }
          }
          return unique.sort((a, b) => a.name.localeCompare(b.name));
        });
      }
    } catch {
      setContactNotice(
        'Could not access device contacts directly. You can select contacts from a .vcf file below.'
      );
    } finally {
      if (timeoutId !== undefined) window.clearTimeout(timeoutId);
      setContactLoading(false);
    }
  };

  const handleVcfContactsSelected = async (
    e: React.ChangeEvent<HTMLInputElement>
  ) => {
    const file = e.target.files?.[0];
    if (!file) return;
    try {
      const content = await file.text();
      const parsed = parseVCardContacts(content);
      if (parsed.length === 0) {
        setContactNotice('No contacts with phone numbers were found in that file.');
      } else {
        setContactNotice(null);
        setDeviceContacts(parsed);
      }
    } catch {
      setContactNotice('Failed to read contacts file.');
    }
    e.target.value = '';
  };

  const openContactModal = async () => {
    setShowAttachMenu(false);
    setContactSearch('');
    setShowContactModal(true);
    if (deviceContacts.length === 0) {
      await loadDeviceContacts();
    }
  };

  const sendSharedContact = (name: string, phone: string) => {
    if (!name.trim() || !phone.trim()) return;
    sendMessage(`Shared contact: ${name.trim()}`, {
      attachment: {
        type: 'contact',
        title: name.trim(),
        subtitle: phone.trim(),
      },
    });
    setContactSearch('');
    setShowContactModal(false);
    setShowAttachMenu(false);
  };

  // Voice recording handlers
  const startVoiceRecording = async () => {
    setShowAttachMenu(false);
    setRecordingSec(0);
    setIsRecordingVoice(true);
    audioChunksRef.current = [];

    recordingTimerRef.current = window.setInterval(() => {
      setRecordingSec((prev) => prev + 1);
    }, 1000);

    try {
      const stream = await navigator.mediaDevices.getUserMedia({ audio: true });
      voiceStreamRef.current = stream;
      const recorder = new MediaRecorder(stream);
      mediaRecorderRef.current = recorder;
      recorder.ondataavailable = (ev) => {
        if (ev.data.size > 0) audioChunksRef.current.push(ev.data);
      };
      recorder.start();
    } catch {
      // Fallback: continue timed voice recording even without mic hardware/permission
      mediaRecorderRef.current = null;
    }
  };

  const stopVoiceRecording = (shouldSend: boolean) => {
    if (recordingTimerRef.current) {
      window.clearInterval(recordingTimerRef.current);
      recordingTimerRef.current = null;
    }
    const finalDuration = Math.max(1, recordingSec);
    const recorder = mediaRecorderRef.current;

    const finalize = (audioUrl?: string) => {
      voiceStreamRef.current?.getTracks().forEach((t) => t.stop());
      voiceStreamRef.current = null;
      mediaRecorderRef.current = null;
      setIsRecordingVoice(false);
      setRecordingSec(0);
      if (shouldSend) {
        sendMessage('', {
          attachment: {
            type: 'voice',
            title: 'Voice message',
            subtitle: formatDuration(finalDuration),
            durationSec: finalDuration,
            url: audioUrl,
          },
        });
      }
    };

    if (recorder && recorder.state !== 'inactive') {
      recorder.onstop = () => {
        const blob = new Blob(audioChunksRef.current, { type: 'audio/webm' });
        const url = blob.size > 0 ? URL.createObjectURL(blob) : undefined;
        finalize(url);
      };
      recorder.stop();
    } else {
      finalize(undefined);
    }
  };

  const renderAttachment = (att: ChatAttachment, isYou: boolean) => {
    if (att.type === 'image' && att.url) {
      return (
        <div className="mb-1.5 rounded-xl overflow-hidden bg-black/10">
          <img
            src={att.url}
            alt={att.title}
            className="w-full max-h-56 object-cover rounded-xl"
          />
        </div>
      );
    }
    if (att.type === 'video' && att.url) {
      return (
        <div className="mb-1.5 rounded-xl overflow-hidden bg-black">
          <video src={att.url} controls className="w-full max-h-56 rounded-xl" />
        </div>
      );
    }
    if (att.type === 'document') {
      const inner = (
        <div
          className={`mb-1.5 p-2.5 rounded-xl flex items-center gap-2.5 ${
            isYou ? 'bg-white/15 hover:bg-white/20' : 'bg-white/80 hover:bg-white'
          } transition-colors`}
        >
          <div className="w-9 h-9 rounded-lg bg-[#5F6CE2] text-white flex items-center justify-center shrink-0">
            <FileText className="w-4 h-4" />
          </div>
          <div className="min-w-0 flex-1">
            <p className="text-[12.5px] font-bold truncate">{att.title}</p>
            {att.subtitle && (
              <p className={`text-[10.5px] ${isYou ? 'text-white/80' : 'text-[#6B7280]'}`}>
                {att.subtitle}
              </p>
            )}
          </div>
        </div>
      );
      if (att.url) {
        return (
          <a
            href={att.url}
            download={att.title}
            target="_blank"
            rel="noreferrer"
            className="block"
          >
            {inner}
          </a>
        );
      }
      return inner;
    }
    if (att.type === 'music') {
      return (
        <div
          className={`mb-1.5 p-2.5 rounded-xl flex flex-col gap-1.5 ${
            isYou ? 'bg-white/15' : 'bg-white/75'
          }`}
        >
          <div className="flex items-center gap-2">
            <div className="w-8 h-8 rounded-lg bg-[#F39C12] text-white flex items-center justify-center shrink-0">
              <Music className="w-4 h-4" />
            </div>
            <div className="min-w-0">
              <p className="text-[12px] font-bold truncate">{att.title}</p>
              {att.subtitle && (
                <p className={`text-[10px] ${isYou ? 'text-white/80' : 'text-[#6B7280]'}`}>
                  {att.subtitle}
                </p>
              )}
            </div>
          </div>
          {att.url && <audio src={att.url} controls className="w-full h-8" />}
        </div>
      );
    }
    if (att.type === 'contact') {
      return (
        <div
          className={`mb-1.5 p-2.5 rounded-xl flex items-center gap-2.5 ${
            isYou ? 'bg-white/15' : 'bg-white/80'
          }`}
        >
          <div className="w-9 h-9 rounded-full bg-[#27AE60] text-white flex items-center justify-center shrink-0">
            <UserCheck className="w-4 h-4" />
          </div>
          <div className="min-w-0">
            <p className="text-[13px] font-bold truncate">{att.title}</p>
            {att.subtitle && (
              <p className={`text-[11px] ${isYou ? 'text-white/85' : 'text-[#6B7280]'}`}>
                {att.subtitle}
              </p>
            )}
          </div>
        </div>
      );
    }
    if (att.type === 'voice') {
      return (
        <div
          className={`mb-1 p-2 rounded-xl flex flex-col gap-1.5 min-w-[190px] ${
            isYou ? 'bg-white/15' : 'bg-white/80'
          }`}
        >
          <div className="flex items-center gap-2">
            <div className="w-8 h-8 rounded-full bg-[#E8445A] text-white flex items-center justify-center shrink-0">
              <Mic className="w-4 h-4" />
            </div>
            <div className="flex-1">
              <p className="text-[12px] font-bold">{att.title}</p>
              <p className={`text-[10px] ${isYou ? 'text-white/85' : 'text-[#6B7280]'}`}>
                {att.subtitle ?? '0:01'}
              </p>
            </div>
          </div>
          {att.url && <audio src={att.url} controls className="w-full h-8" />}
        </div>
      );
    }
    return null;
  };

  let lastDateKey = '';

  return (
    <div className="min-h-screen bg-[#FDF8F8] flex flex-col md:pl-22">
      {/* Hidden File Inputs */}
      <input
        ref={cameraFileInputRef}
        type="file"
        accept="image/*"
        capture="environment"
        onChange={handleMediaFileSelected}
        className="hidden"
      />
      <input
        ref={mediaFileInputRef}
        type="file"
        accept="image/*,video/*"
        onChange={handleMediaFileSelected}
        className="hidden"
      />
      <input
        ref={docFileInputRef}
        type="file"
        accept=".pdf,.doc,.docx,.ppt,.pptx,.xls,.xlsx,.txt,.csv,.rtf,.odt,.ods,.odp,application/pdf,application/msword,application/vnd.openxmlformats-officedocument.wordprocessingml.document,application/vnd.ms-powerpoint,application/vnd.openxmlformats-officedocument.presentationml.presentation,application/vnd.ms-excel,application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
        onChange={handleDocumentFileSelected}
        className="hidden"
      />
      <input
        ref={musicFileInputRef}
        type="file"
        accept="audio/*"
        onChange={handleMusicFileSelected}
        className="hidden"
      />
      <input
        ref={vcfFileInputRef}
        type="file"
        accept=".vcf,text/vcard"
        onChange={handleVcfContactsSelected}
        className="hidden"
      />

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

      {/* Messages with WhatsApp-style centered Date Records & Tick Status */}
      <main className="flex-1 max-w-4xl w-full mx-auto px-4 py-4 flex flex-col">
        <div className="flex-1 space-y-3">
          {messages.map((msg) => {
            const msgDateKey = getLocalDateKey(msg.sentAt);
            const showDateHeader = msgDateKey !== lastDateKey;
            lastDateKey = msgDateKey;
            const isYou = msg.sender === 'you';

            return (
              <React.Fragment key={msg.id}>
                {showDateHeader && (
                  <div className="flex justify-center my-3">
                    <span className="px-3.5 py-1 rounded-xl bg-gray-200/85 text-[11.5px] font-semibold text-[#4B5563] shadow-2xs">
                      {formatDateRecordLabel(msg.sentAt)}
                    </span>
                  </div>
                )}

                <div className={`flex ${isYou ? 'justify-end' : 'justify-start'}`}>
                  <div
                    className={`max-w-[78%] sm:max-w-[65%] px-3.5 py-2.5 rounded-2xl ${
                      isYou
                        ? 'bg-[#E8445A] text-white'
                        : 'bg-[#9B59B6]/20 text-[#1A1A2E]'
                    }`}
                  >
                    {msg.attachment && renderAttachment(msg.attachment, isYou)}
                    {msg.text && (
                      <p className="text-[14px] font-medium leading-snug">{msg.text}</p>
                    )}
                    <div
                      className={`mt-1 flex items-center gap-1.5 ${
                        isYou ? 'justify-end' : 'justify-start'
                      }`}
                    >
                      <span
                        className={`text-[10px] ${
                          isYou ? 'text-white/80' : 'text-[#6B7280]'
                        }`}
                      >
                        {msg.timestamp}
                      </span>
                      {isYou && <MessageTicks status={msg.status} />}
                    </div>
                  </div>
                </div>
              </React.Fragment>
            );
          })}
          <div ref={bottomRef} />
        </div>
      </main>

      {/* WhatsApp-style Attachment Tray */}
      {showAttachMenu && (
        <div className="sticky bottom-[70px] z-20 px-4 pb-2">
          <div className="max-w-4xl mx-auto bg-white rounded-2xl border border-[#F0F0F0] shadow-[0_10px_28px_rgba(0,0,0,0.12)] p-4">
            <div className="flex items-center justify-between mb-3">
              <span className="text-[12px] font-bold text-[#1A1A2E]">
                Share Attachment
              </span>
              <button
                type="button"
                onClick={() => setShowAttachMenu(false)}
                className="text-[#9E9E9E] hover:text-[#1A1A2E] cursor-pointer"
              >
                <X className="w-4 h-4" />
              </button>
            </div>
            <div className="grid grid-cols-3 sm:grid-cols-5 gap-2 sm:gap-3 text-center">
              <button
                type="button"
                onClick={openCamera}
                className="flex flex-col items-center gap-1.5 p-2 rounded-xl hover:bg-[#FFF5F6] cursor-pointer"
              >
                <div className="w-11 h-11 rounded-full bg-[#E8445A] text-white flex items-center justify-center shadow-xs">
                  <Camera className="w-5 h-5" />
                </div>
                <span className="text-[11px] font-semibold text-[#1A1A2E] leading-tight">Camera</span>
              </button>

              <button
                type="button"
                onClick={() => mediaFileInputRef.current?.click()}
                className="flex flex-col items-center gap-1.5 p-2 rounded-xl hover:bg-[#F5F3FF] cursor-pointer"
              >
                <div className="w-11 h-11 rounded-full bg-[#9B59B6] text-white flex items-center justify-center shadow-xs">
                  <ImageIcon className="w-5 h-5" />
                </div>
                <span className="text-[11px] font-semibold text-[#1A1A2E] leading-tight">
                  Gallery
                </span>
              </button>

              <button
                type="button"
                onClick={() => {
                  setShowAttachMenu(false);
                  docFileInputRef.current?.click();
                }}
                className="flex flex-col items-center gap-1.5 p-2 rounded-xl hover:bg-[#EEF0FF] cursor-pointer"
              >
                <div className="w-11 h-11 rounded-full bg-[#5F6CE2] text-white flex items-center justify-center shadow-xs">
                  <FileText className="w-5 h-5" />
                </div>
                <span className="text-[11px] font-semibold text-[#1A1A2E] leading-tight">Document</span>
              </button>

              <button
                type="button"
                onClick={() => {
                  setShowAttachMenu(false);
                  musicFileInputRef.current?.click();
                }}
                className="flex flex-col items-center gap-1.5 p-2 rounded-xl hover:bg-[#FFFBEB] cursor-pointer"
              >
                <div className="w-11 h-11 rounded-full bg-[#F39C12] text-white flex items-center justify-center shadow-xs">
                  <Music className="w-5 h-5" />
                </div>
                <span className="text-[11px] font-semibold text-[#1A1A2E] leading-tight">Audio</span>
              </button>

              <button
                type="button"
                onClick={openContactModal}
                className="flex flex-col items-center gap-1.5 p-2 rounded-xl hover:bg-[#ECFDF5] cursor-pointer"
              >
                <div className="w-11 h-11 rounded-full bg-[#27AE60] text-white flex items-center justify-center shadow-xs">
                  <UserCheck className="w-5 h-5" />
                </div>
                <span className="text-[11px] font-semibold text-[#1A1A2E] leading-tight">Contact</span>
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Composer / Voice Recorder Bar */}
      <div className="sticky bottom-0 bg-white border-t border-gray-200 px-3 py-3 pb-5 md:pb-3">
        {isRecordingVoice ? (
          <div className="max-w-4xl mx-auto flex items-center gap-3 bg-[#FFF5F6] border border-[#E8445A]/25 rounded-full px-4 py-2">
            <span className="w-2.5 h-2.5 rounded-full bg-[#E8445A] animate-pulse shrink-0" />
            <span className="text-[13px] font-bold text-[#1A1A2E] tabular-nums">
              Recording {formatDuration(recordingSec)}
            </span>
            <span className="text-[11px] text-[#6B7280] flex-1 truncate">
              Voice message in progress...
            </span>
            <button
              type="button"
              onClick={() => stopVoiceRecording(false)}
              aria-label="Cancel voice recording"
              className="w-9 h-9 rounded-full bg-white text-[#E74C3C] flex items-center justify-center shadow-2xs cursor-pointer"
            >
              <Trash2 className="w-4 h-4" />
            </button>
            <button
              type="button"
              onClick={() => stopVoiceRecording(true)}
              aria-label="Send voice recording"
              className="px-3.5 h-9 rounded-full bg-[#E8445A] text-white text-[12px] font-bold flex items-center gap-1.5 cursor-pointer"
            >
              <Square className="w-3.5 h-3.5" fill="currentColor" />
              <span>Send</span>
            </button>
          </div>
        ) : (
          <form
            onSubmit={handleSend}
            className="max-w-4xl mx-auto flex items-center gap-2"
          >
            <button
              type="button"
              onClick={() => setShowAttachMenu((v) => !v)}
              aria-label="Attach media, music or contact"
              className={`w-10 h-10 rounded-full flex items-center justify-center shrink-0 transition-colors cursor-pointer ${
                showAttachMenu
                  ? 'bg-[#E8445A]/15 text-[#E8445A]'
                  : 'bg-gray-100 text-[#6B7280] hover:bg-gray-200'
              }`}
            >
              <Paperclip className="w-5 h-5" />
            </button>

            <input
              type="text"
              value={draft}
              onChange={(e) => setDraft(e.target.value)}
              placeholder="Type a message..."
              className="flex-1 px-4 py-2.5 rounded-full bg-gray-100 text-[14px] focus:outline-none focus:ring-2 focus:ring-[#E8445A]/20"
            />

            <button
              type="button"
              onClick={startVoiceRecording}
              aria-label="Record voice message"
              title="Voice recording"
              className="w-10 h-10 rounded-full bg-[#9B59B6]/12 hover:bg-[#9B59B6]/20 text-[#9B59B6] flex items-center justify-center shrink-0 transition-colors cursor-pointer"
            >
              <Mic className="w-5 h-5" />
            </button>

            <button
              type="submit"
              aria-label="Send message"
              className="w-10 h-10 rounded-full bg-[#E8445A] hover:bg-[#d6384d] text-white flex items-center justify-center shrink-0 transition-colors cursor-pointer"
            >
              <Send className="w-4 h-4" />
            </button>
          </form>
        )}
      </div>

      {/* Camera Modal */}
      {showCameraModal && (
        <div
          onClick={closeCamera}
          className="fixed inset-0 z-50 bg-black/75 flex items-center justify-center p-4"
        >
          <div
            onClick={(e) => e.stopPropagation()}
            className="w-full max-w-md bg-white rounded-3xl overflow-hidden shadow-2xl"
          >
            <div className="px-4 py-3 flex items-center justify-between border-b border-[#F0F0F0]">
              <h3 className="text-[15px] font-bold text-[#1A1A2E]">Camera Photo</h3>
              <button
                type="button"
                onClick={closeCamera}
                className="w-8 h-8 rounded-full flex items-center justify-center text-[#6B7280] hover:bg-gray-100 cursor-pointer"
              >
                <X className="w-4 h-4" />
              </button>
            </div>
            <div className="p-4 space-y-3">
              {cameraError ? (
                <div className="p-6 rounded-2xl bg-[#FFF5F6] text-center text-[13px] text-[#6B7280]">
                  {cameraError}
                </div>
              ) : (
                <video
                  ref={cameraVideoRef}
                  autoPlay
                  playsInline
                  muted
                  className="w-full h-64 object-cover rounded-2xl bg-black"
                />
              )}
              <div className="flex gap-2">
                {!cameraError && (
                  <button
                    type="button"
                    onClick={captureCameraPhoto}
                    className="flex-1 py-2.5 rounded-xl bg-[#E8445A] text-white text-[13px] font-bold cursor-pointer"
                  >
                    Capture &amp; Send
                  </button>
                )}
                <button
                  type="button"
                  onClick={() => cameraFileInputRef.current?.click()}
                  className="flex-1 py-2.5 rounded-xl border border-[#E0E0E0] text-[#1A1A2E] text-[13px] font-semibold cursor-pointer"
                >
                  Choose Camera File
                </button>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* Contact Share Modal */}
      {showContactModal && (() => {
        const q = contactSearch.trim().toLowerCase();
        const filteredContacts = q
          ? deviceContacts.filter(
              (c) =>
                c.name.toLowerCase().includes(q) ||
                c.phone.toLowerCase().includes(q)
            )
          : deviceContacts;

        return (
          <div
            onClick={() => setShowContactModal(false)}
            className="fixed inset-0 z-50 bg-black/50 flex items-center justify-center p-4"
          >
            <div
              onClick={(e) => e.stopPropagation()}
              className="w-full max-w-md bg-white rounded-3xl p-5 shadow-2xl space-y-3"
            >
              <div className="flex items-center justify-between">
                <h3 className="text-[16px] font-bold text-[#1A1A2E] flex items-center gap-2">
                  <UserCheck className="w-5 h-5 text-[#27AE60]" />
                  <span>Share Contact</span>
                </h3>
                <button
                  type="button"
                  onClick={() => setShowContactModal(false)}
                  className="text-[#9E9E9E] cursor-pointer"
                >
                  <X className="w-4 h-4" />
                </button>
              </div>

              <div className="relative">
                <Search className="w-4 h-4 text-[#9E9E9E] absolute left-3 top-1/2 -translate-y-1/2 pointer-events-none" />
                <input
                  type="text"
                  value={contactSearch}
                  onChange={(e) => setContactSearch(e.target.value)}
                  placeholder="Search contacts..."
                  className="w-full pl-9 pr-8 py-2 rounded-xl border border-[#E0E0E0] text-[13px] focus:outline-none focus:border-[#27AE60]"
                />
                {contactSearch && (
                  <button
                    type="button"
                    onClick={() => setContactSearch('')}
                    className="absolute right-2.5 top-1/2 -translate-y-1/2 text-[#9E9E9E] hover:text-[#1A1A2E] cursor-pointer"
                  >
                    <X className="w-3.5 h-3.5" />
                  </button>
                )}
              </div>

              {contactLoading ? (
                <div className="py-8 text-center text-[13px] text-[#6B7280]">
                  Accessing contacts...
                </div>
              ) : filteredContacts.length > 0 ? (
                <div className="space-y-2 max-h-72 overflow-y-auto pr-0.5">
                  {filteredContacts.map((c) => (
                    <button
                      key={`${c.name}-${c.phone}`}
                      type="button"
                      onClick={() => sendSharedContact(c.name, c.phone)}
                      className="w-full text-left p-2.5 rounded-xl border border-[#F0F0F0] hover:bg-[#ECFDF5] flex items-center justify-between cursor-pointer"
                    >
                      <div className="min-w-0 pr-2">
                        <p className="text-[13px] font-bold text-[#1A1A2E] truncate">
                          {c.name}
                        </p>
                        <p className="text-[11px] text-[#6B7280] truncate">
                          {c.phone}
                        </p>
                      </div>
                      <Send className="w-4 h-4 text-[#27AE60] shrink-0" />
                    </button>
                  ))}
                </div>
              ) : (
                <div className="py-5 px-3 text-center space-y-2.5">
                  <p className="text-[12.5px] text-[#6B7280]">
                    {contactNotice ||
                      (deviceContacts.length > 0
                        ? 'No matching contacts found.'
                        : 'Select contacts from your device to share.')}
                  </p>
                  <div className="flex items-center justify-center gap-2">
                    <button
                      type="button"
                      onClick={loadDeviceContacts}
                      className="px-3.5 py-2 rounded-xl bg-[#27AE60] text-white text-[12px] font-bold cursor-pointer"
                    >
                      Access Contacts
                    </button>
                    <button
                      type="button"
                      onClick={() => vcfFileInputRef.current?.click()}
                      className="px-3.5 py-2 rounded-xl border border-[#E0E0E0] text-[#1A1A2E] text-[12px] font-semibold cursor-pointer"
                    >
                      Import .vcf
                    </button>
                  </div>
                </div>
              )}
            </div>
          </div>
        );
      })()}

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
