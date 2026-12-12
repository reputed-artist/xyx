import React, { useRef, useState } from 'react';
import { Camera, CheckCircle2, ImagePlus, MapPin, ShieldCheck, X } from 'lucide-react';
import { useApp } from '../context/AppContext';

interface SubmitProofModalProps {
  linkedType: 'plan' | 'challenge' | 'goal';
  linkedId: string;
  linkedTitle: string;
  onClose: () => void;
}

export const SubmitProofModal: React.FC<SubmitProofModalProps> = ({
  linkedType,
  linkedId,
  linkedTitle,
  onClose,
}) => {
  const { submitActivityProof, activeRole } = useApp();
  const fileInputRef = useRef<HTMLInputElement>(null);
  const cameraInputRef = useRef<HTMLInputElement>(null);

  const [photoUrl, setPhotoUrl] = useState<string | null>(null);
  const [note, setNote] = useState('');
  const [locationTag, setLocationTag] = useState('');

  const handleFile = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    const reader = new FileReader();
    reader.onload = () => {
      if (typeof reader.result === 'string') setPhotoUrl(reader.result);
    };
    reader.readAsDataURL(file);
  };

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!photoUrl && !note.trim()) return;
    submitActivityProof({
      linkedType,
      linkedId,
      text:
        note.trim() ||
        `Completed "${linkedTitle}" together!`,
      imageUrl: photoUrl ?? undefined,
      locationTag: locationTag.trim() || 'Checked in together',
    });
    onClose();
  };

  const partnerName = activeRole === 'male' ? 'Priya' : 'Arjun';

  return (
    <div
      onClick={onClose}
      className="fixed inset-0 z-50 bg-black/50 backdrop-blur-[2px] flex items-end sm:items-center justify-center"
    >
      <input
        ref={fileInputRef}
        type="file"
        accept="image/*"
        onChange={handleFile}
        className="hidden"
      />
      <input
        ref={cameraInputRef}
        type="file"
        accept="image/*"
        capture="environment"
        onChange={handleFile}
        className="hidden"
      />

      <form
        onClick={(e) => e.stopPropagation()}
        onSubmit={handleSubmit}
        className="w-full sm:max-w-lg bg-white rounded-t-[28px] sm:rounded-[28px] p-6 space-y-4 shadow-2xl"
      >
        <div className="flex items-start justify-between gap-3">
          <div>
            <span className="inline-flex items-center gap-1 text-[11px] font-semibold text-[#9B59B6] bg-[#9B59B6]/10 px-2.5 py-0.5 rounded-full">
              <ShieldCheck className="w-3.5 h-3.5" />
              Activity Proof → Moments
            </span>
            <h3 className="text-[19px] font-extrabold text-[#1A1A2E] mt-1.5">
              {linkedTitle}
            </h3>
            <p className="text-[12px] text-[#6B7280] mt-0.5">
              Upload photo proof &amp; check-in. {partnerName} will verify it on Moments.
            </p>
          </div>
          <button
            type="button"
            onClick={onClose}
            className="w-8 h-8 rounded-full bg-[#F5F5F5] flex items-center justify-center text-[#6B7280] cursor-pointer"
          >
            <X className="w-4 h-4" />
          </button>
        </div>

        {photoUrl ? (
          <div className="relative rounded-2xl overflow-hidden h-48 bg-gray-100">
            <img
              src={photoUrl}
              alt="Proof preview"
              className="w-full h-full object-cover"
            />
            <button
              type="button"
              onClick={() => setPhotoUrl(null)}
              className="absolute top-2.5 right-2.5 w-8 h-8 rounded-full bg-black/75 text-white flex items-center justify-center cursor-pointer"
            >
              <X className="w-4 h-4" />
            </button>
          </div>
        ) : (
          <div className="grid grid-cols-2 gap-3">
            <button
              type="button"
              onClick={() => cameraInputRef.current?.click()}
              className="h-16 rounded-[14px] bg-[#E8445A]/[0.08] border border-[#E8445A]/30 flex items-center justify-center gap-2 text-[#E8445A] font-semibold text-[14px] cursor-pointer"
            >
              <Camera className="w-5 h-5" />
              <span>Take Proof</span>
            </button>
            <button
              type="button"
              onClick={() => fileInputRef.current?.click()}
              className="h-16 rounded-[14px] bg-[#9B59B6]/[0.08] border border-[#9B59B6]/30 flex items-center justify-center gap-2 text-[#9B59B6] font-semibold text-[14px] cursor-pointer"
            >
              <ImagePlus className="w-5 h-5" />
              <span>Upload Photo</span>
            </button>
          </div>
        )}

        <div className="relative">
          <MapPin className="w-4 h-4 text-[#9E9E9E] absolute left-3.5 top-1/2 -translate-y-1/2" />
          <input
            type="text"
            value={locationTag}
            onChange={(e) => setLocationTag(e.target.value)}
            placeholder="Location check-in (e.g. Oakwood Park, Home Kitchen)"
            className="w-full pl-10 pr-4 py-2.5 rounded-xl border border-[#E0E0E0] text-[13px] focus:outline-none focus:border-[#E8445A]"
          />
        </div>

        <textarea
          value={note}
          onChange={(e) => setNote(e.target.value)}
          rows={3}
          placeholder="Add proof note or memory..."
          className="w-full p-3.5 text-[14px] rounded-xl border border-[#E0E0E0] focus:outline-none focus:border-[#E8445A] resize-none"
        />

        <button
          type="submit"
          disabled={!photoUrl && !note.trim()}
          className="w-full py-3 rounded-xl bg-[#E8445A] hover:bg-[#d6384d] disabled:opacity-50 text-white font-semibold text-[15px] flex items-center justify-center gap-2 cursor-pointer"
        >
          <CheckCircle2 className="w-4 h-4" />
          <span>Post Proof to Moments</span>
        </button>
      </form>
    </div>
  );
};
