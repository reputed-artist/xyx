import React, { useEffect, useRef, useState } from 'react';
import {
  Camera,
  CameraOff,
  Mic,
  MicOff,
  PhoneOff,
  Radio,
  SwitchCamera,
  Video,
  Volume2,
} from 'lucide-react';
import {
  ConnectionState,
  LocalTrackPublication,
  RemoteParticipant,
  RemoteTrack,
  RemoteTrackPublication,
  Room,
  RoomEvent,
  Track,
} from 'livekit-client';

export type CallMode = 'audio' | 'video';

interface LiveKitCallModalProps {
  mode: CallMode;
  partnerName: string;
  partnerAvatarUrl: string;
  participantName: string;
  participantIdentity: string;
  roomName: string;
  onClose: (summaryMessage?: string) => void;
}

export const LiveKitCallModal: React.FC<LiveKitCallModalProps> = ({
  mode,
  partnerName,
  partnerAvatarUrl,
  participantName,
  participantIdentity,
  roomName,
  onClose,
}) => {
  const [activeMode, setActiveMode] = useState<CallMode>(mode);
  const [statusLabel, setStatusLabel] = useState<string>('Connecting to LiveKit...');
  const [isConnected, setIsConnected] = useState(false);
  const [isConfigured, setIsConfigured] = useState<boolean | null>(null);
  const [errorMessage, setErrorMessage] = useState<string>('');
  const [micMuted, setMicMuted] = useState(false);
  const [cameraOff, setCameraOff] = useState(mode === 'audio');
  const [facingMode, setFacingMode] = useState<'user' | 'environment'>('user');
  const [remoteParticipantConnected, setRemoteParticipantConnected] = useState(false);
  const [remoteHasVideo, setRemoteHasVideo] = useState(false);
  const [elapsedSeconds, setElapsedSeconds] = useState(0);

  const roomRef = useRef<Room | null>(null);
  const previewStreamRef = useRef<MediaStream | null>(null);
  const localVideoRef = useRef<HTMLVideoElement | null>(null);
  const remoteVideoRef = useRef<HTMLVideoElement | null>(null);
  const remoteAudioContainerRef = useRef<HTMLDivElement | null>(null);
  const elapsedRef = useRef<number>(0);

  useEffect(() => {
    elapsedRef.current = elapsedSeconds;
  }, [elapsedSeconds]);

  useEffect(() => {
    if (!isConnected) return;
    const timer = window.setInterval(() => {
      setElapsedSeconds((s) => s + 1);
    }, 1000);
    return () => window.clearInterval(timer);
  }, [isConnected]);

  const attachLocalTrackToPreview = (room: Room) => {
    const pub = Array.from(room.localParticipant.videoTrackPublications.values()).find(
      (p) => p.track && !p.isMuted
    );
    if (pub?.track && localVideoRef.current) {
      pub.track.attach(localVideoRef.current);
    }
  };

  useEffect(() => {
    let cancelled = false;

    const startCall = async () => {
      try {
        const res = await fetch('/api/livekit/token', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            roomName,
            participantName,
            participantIdentity,
            callType: mode,
          }),
        });

        const data = await res.json();
        if (cancelled) return;

        if (!data.configured || !data.token || !data.wsUrl) {
          setIsConfigured(false);
          setStatusLabel('LiveKit server awaiting credentials');
          setErrorMessage(
            data.message ||
              'Set LIVEKIT_URL, LIVEKIT_API_KEY, and LIVEKIT_API_SECRET on the server to connect with your partner.'
          );

          // Provide local device preview when browser permits media access
          if (navigator.mediaDevices?.getUserMedia) {
            try {
              const stream = await navigator.mediaDevices.getUserMedia({
                audio: true,
                video: mode === 'video',
              });
              if (cancelled) {
                stream.getTracks().forEach((t) => t.stop());
                return;
              }
              previewStreamRef.current = stream;
              if (localVideoRef.current && mode === 'video') {
                localVideoRef.current.srcObject = stream;
              }
            } catch {
              // Ignore if user denied camera/mic permission
            }
          }
          return;
        }

        setIsConfigured(true);
        const room = new Room({
          adaptiveStream: true,
          dynacast: true,
        });
        roomRef.current = room;

        room.on(RoomEvent.ConnectionStateChanged, (state: ConnectionState) => {
          if (cancelled) return;
          if (state === ConnectionState.Connected) {
            setIsConnected(true);
            setStatusLabel(
              room.remoteParticipants.size > 0
                ? 'Connected'
                : `Waiting for ${partnerName}...`
            );
          } else if (state === ConnectionState.Reconnecting) {
            setStatusLabel('Reconnecting...');
          } else if (state === ConnectionState.Disconnected) {
            setIsConnected(false);
            setStatusLabel('Call ended');
          }
        });

        room.on(RoomEvent.ParticipantConnected, (_participant: RemoteParticipant) => {
          if (cancelled) return;
          setRemoteParticipantConnected(true);
          setStatusLabel('Connected');
        });

        room.on(RoomEvent.ParticipantDisconnected, () => {
          if (cancelled) return;
          const remaining = room.remoteParticipants.size > 0;
          setRemoteParticipantConnected(remaining);
          if (!remaining) {
            setRemoteHasVideo(false);
            setStatusLabel(`${partnerName} left the call`);
          }
        });

        room.on(
          RoomEvent.TrackSubscribed,
          (
            track: RemoteTrack,
            _publication: RemoteTrackPublication,
            _participant: RemoteParticipant
          ) => {
            if (cancelled) return;
            if (track.kind === Track.Kind.Video && remoteVideoRef.current) {
              track.attach(remoteVideoRef.current);
              setRemoteHasVideo(true);
            } else if (
              track.kind === Track.Kind.Audio &&
              remoteAudioContainerRef.current
            ) {
              const audioEl = track.attach();
              remoteAudioContainerRef.current.appendChild(audioEl);
            }
          }
        );

        room.on(
          RoomEvent.TrackUnsubscribed,
          (track: RemoteTrack) => {
            track.detach().forEach((el) => el.remove());
            if (track.kind === Track.Kind.Video) {
              setRemoteHasVideo(false);
            }
          }
        );

        room.on(RoomEvent.LocalTrackPublished, (pub: LocalTrackPublication) => {
          if (pub.kind === Track.Kind.Video && localVideoRef.current && pub.track) {
            pub.track.attach(localVideoRef.current);
          }
        });

        await room.connect(data.wsUrl, data.token);
        if (cancelled) {
          await room.disconnect();
          return;
        }

        setIsConnected(true);
        setRemoteParticipantConnected(room.remoteParticipants.size > 0);
        setStatusLabel(
          room.remoteParticipants.size > 0
            ? 'Connected'
            : `Waiting for ${partnerName}...`
        );

        try {
          await room.localParticipant.setMicrophoneEnabled(true);
          if (mode === 'video') {
            await room.localParticipant.setCameraEnabled(true);
            attachLocalTrackToPreview(room);
          }
        } catch {
          setErrorMessage(
            'Connected to LiveKit room, but microphone/camera permission was blocked by the browser.'
          );
        }
      } catch (err) {
        if (!cancelled) {
          setStatusLabel('Connection failed');
          setErrorMessage(
            err instanceof Error
              ? err.message
              : 'Unable to reach LiveKit room.'
          );
        }
      }
    };

    startCall();

    return () => {
      cancelled = true;
      if (roomRef.current) {
        roomRef.current.disconnect();
        roomRef.current = null;
      }
      if (previewStreamRef.current) {
        previewStreamRef.current.getTracks().forEach((t) => t.stop());
        previewStreamRef.current = null;
      }
    };
  }, [mode, partnerName, participantIdentity, participantName, roomName]);

  const formatDuration = (secs: number) => {
    const mins = Math.floor(secs / 60)
      .toString()
      .padStart(2, '0');
    const rem = (secs % 60).toString().padStart(2, '0');
    return `${mins}:${rem}`;
  };

  const toggleMic = async () => {
    const nextMuted = !micMuted;
    setMicMuted(nextMuted);
    if (roomRef.current) {
      await roomRef.current.localParticipant.setMicrophoneEnabled(!nextMuted);
    } else if (previewStreamRef.current) {
      previewStreamRef.current.getAudioTracks().forEach((t) => {
        t.enabled = !nextMuted;
      });
    }
  };

  const toggleCamera = async () => {
    const nextOff = !cameraOff;
    setCameraOff(nextOff);
    setActiveMode(nextOff ? 'audio' : 'video');
    if (roomRef.current) {
      await roomRef.current.localParticipant.setCameraEnabled(!nextOff);
      if (!nextOff) {
        attachLocalTrackToPreview(roomRef.current);
      }
    } else if (previewStreamRef.current) {
      previewStreamRef.current.getVideoTracks().forEach((t) => {
        t.enabled = !nextOff;
      });
    }
  };

  const switchCameraFacing = async () => {
    const nextFacing = facingMode === 'user' ? 'environment' : 'user';
    setFacingMode(nextFacing);
    if (roomRef.current && !cameraOff) {
      await roomRef.current.localParticipant.setCameraEnabled(true, {
        facingMode: nextFacing,
      });
      attachLocalTrackToPreview(roomRef.current);
    }
  };

  const handleEndCall = async () => {
    if (roomRef.current) {
      await roomRef.current.disconnect();
      roomRef.current = null;
    }
    if (previewStreamRef.current) {
      previewStreamRef.current.getTracks().forEach((t) => t.stop());
      previewStreamRef.current = null;
    }
    const secs = elapsedRef.current;
    const prefix = activeMode === 'video' ? '📹 Video call' : '📞 Voice call';
    const summary =
      secs > 0 ? `${prefix} (${formatDuration(secs)})` : `${prefix} ended`;
    onClose(summary);
  };

  return (
    <div className="fixed inset-0 z-50 bg-[#1A1A2E]/95 backdrop-blur-md flex flex-col justify-between text-white">
      <div ref={remoteAudioContainerRef} className="hidden" />

      {/* Top Call Bar */}
      <div className="px-5 pt-5 pb-3 flex items-center justify-between">
        <div className="flex items-center gap-2.5">
          <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-white/10 text-[11px] font-bold tracking-wide">
            <Radio className="w-3.5 h-3.5 text-[#E8445A]" />
            <span>LiveKit {activeMode === 'video' ? 'Video' : 'Voice'}</span>
          </span>
          {isConnected && (
            <span className="text-[12px] font-mono text-white/80">
              {formatDuration(elapsedSeconds)}
            </span>
          )}
        </div>

        <span className="text-[11px] text-white/60 font-medium">
          Room: {roomName}
        </span>
      </div>

      {/* Main Call Stage */}
      <div className="flex-1 relative flex items-center justify-center px-5 overflow-hidden">
        {activeMode === 'video' && remoteHasVideo ? (
          <video
            ref={remoteVideoRef}
            autoPlay
            playsInline
            className="w-full h-full max-h-[70vh] rounded-3xl object-cover bg-black shadow-2xl"
          />
        ) : (
          <div className="flex flex-col items-center text-center max-w-sm">
            <div className="relative mb-5">
              <div
                className={`w-28 h-28 rounded-full p-1 bg-gradient-to-br from-[#E8445A] to-[#9B59B6] ${
                  isConnected && !remoteParticipantConnected ? 'animate-pulse' : ''
                }`}
              >
                <img
                  src={partnerAvatarUrl}
                  alt={partnerName}
                  className="w-full h-full rounded-full object-cover border-2 border-[#1A1A2E]"
                />
              </div>
              <span className="absolute -bottom-1 right-1 w-7 h-7 rounded-full bg-[#E8445A] flex items-center justify-center border-2 border-[#1A1A2E]">
                {activeMode === 'video' ? (
                  <Video className="w-3.5 h-3.5 text-white" />
                ) : (
                  <Volume2 className="w-3.5 h-3.5 text-white" />
                )}
              </span>
            </div>

            <h2 className="text-[22px] font-extrabold">{partnerName}</h2>
            <p className="text-[13px] text-white/75 mt-1">{statusLabel}</p>

            {errorMessage && (
              <div className="mt-4 px-4 py-3 rounded-2xl bg-white/10 border border-white/15 text-[12px] text-white/85 leading-relaxed">
                {errorMessage}
              </div>
            )}
            {isConfigured === false && (
              <p className="mt-2 text-[11px] text-white/55">
                Server env vars required: LIVEKIT_URL, LIVEKIT_API_KEY, LIVEKIT_API_SECRET
              </p>
            )}
          </div>
        )}

        {/* Local Self-View PiP when camera is active */}
        {!cameraOff && (
          <div className="absolute right-6 bottom-4 w-28 h-40 rounded-2xl overflow-hidden border-2 border-white/30 bg-black shadow-xl">
            <video
              ref={localVideoRef}
              autoPlay
              muted
              playsInline
              className="w-full h-full object-cover"
            />
          </div>
        )}
      </div>

      {/* Bottom Controls */}
      <div className="px-6 pb-8 pt-4 flex items-center justify-center gap-4">
        <button
          type="button"
          onClick={toggleMic}
          aria-label={micMuted ? 'Unmute microphone' : 'Mute microphone'}
          className={`w-13 h-13 rounded-full flex items-center justify-center transition-colors cursor-pointer ${
            micMuted
              ? 'bg-white text-[#1A1A2E]'
              : 'bg-white/15 hover:bg-white/25 text-white'
          }`}
        >
          {micMuted ? <MicOff className="w-5 h-5" /> : <Mic className="w-5 h-5" />}
        </button>

        <button
          type="button"
          onClick={toggleCamera}
          aria-label={cameraOff ? 'Turn camera on' : 'Turn camera off'}
          className={`w-13 h-13 rounded-full flex items-center justify-center transition-colors cursor-pointer ${
            cameraOff
              ? 'bg-white/15 hover:bg-white/25 text-white'
              : 'bg-[#9B59B6] text-white'
          }`}
        >
          {cameraOff ? (
            <CameraOff className="w-5 h-5" />
          ) : (
            <Camera className="w-5 h-5" />
          )}
        </button>

        {!cameraOff && (
          <button
            type="button"
            onClick={switchCameraFacing}
            aria-label="Switch camera"
            className="w-13 h-13 rounded-full bg-white/15 hover:bg-white/25 text-white flex items-center justify-center transition-colors cursor-pointer"
          >
            <SwitchCamera className="w-5 h-5" />
          </button>
        )}

        <button
          type="button"
          onClick={handleEndCall}
          aria-label="End call"
          className="w-14 h-14 rounded-full bg-[#E74C3C] hover:bg-[#c0392b] text-white flex items-center justify-center shadow-lg cursor-pointer"
        >
          <PhoneOff className="w-6 h-6" />
        </button>
      </div>
    </div>
  );
};
