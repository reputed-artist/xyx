import React, { useRef, useState } from 'react';
import {
  Camera,
  ImagePlus,
  Sliders,
  Sun,
  Contrast,
  Crop,
  Video,
  X,
  ShieldCheck,
  MapPin,
} from 'lucide-react';
import { useApp } from '../context/AppContext';

interface AddMomentModalProps {
  onClose: () => void;
}

type FilterOption = 'None' | 'Warm' | 'Cool' | 'Mono';
type CropRatio = 'Original' | 'Square' | '4:5';

export const AddMomentModal: React.FC<AddMomentModalProps> = ({ onClose }) => {
  const { addMoment, submitActivityProof, plans, challenges, lifeGoals } = useApp();
  const fileInputRef = useRef<HTMLInputElement>(null);
  const cameraInputRef = useRef<HTMLInputElement>(null);

  const [caption, setCaption] = useState('');
  const [imageDataUrl, setImageDataUrl] = useState<string | null>(null);
  const [videoName, setVideoName] = useState<string | null>(null);
  const [isEditingImage, setIsEditingImage] = useState(false);

  const [brightness, setBrightness] = useState(100);
  const [contrast, setContrast] = useState(100);
  const [filter, setFilter] = useState<FilterOption>('None');
  const [cropRatio, setCropRatio] = useState<CropRatio>('Original');

  // Optional Activity Proof Linkage
  const [proofLink, setProofLink] = useState<string>('');
  const [locationTag, setLocationTag] = useState<string>('');

  const linkableItems = [
    ...plans
      .filter((p) => !p.isRequest && p.proofStatus !== 'verified')
      .map((p) => ({ value: `plan:${p.id}`, label: `Plan · ${p.title}` })),
    ...challenges
      .filter((c) => c.status === 'accepted' && c.proofStatus !== 'verified')
      .map((c) => ({ value: `challenge:${c.id}`, label: `Challenge · ${c.title}` })),
    ...lifeGoals
      .filter((g) => g.status !== 'achieved')
      .map((g) => ({ value: `goal:${g.id}`, label: `Life Goal · ${g.title}` })),
  ];

  const handleFilePicked = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    if (file.type.startsWith('video/')) {
      setVideoName(file.name);
      setImageDataUrl(null);
      setIsEditingImage(false);
      return;
    }
    const reader = new FileReader();
    reader.onload = () => {
      if (typeof reader.result === 'string') {
        setImageDataUrl(reader.result);
        setVideoName(null);
        setIsEditingImage(true);
      }
    };
    reader.readAsDataURL(file);
  };

  const getCssFilter = () => {
    const parts = [`brightness(${brightness}%)`, `contrast(${contrast}%)`];
    if (filter === 'Warm') parts.push('sepia(25%) saturate(130%)');
    if (filter === 'Cool') parts.push('hue-rotate(15deg) saturate(110%)');
    if (filter === 'Mono') parts.push('grayscale(100%)');
    return parts.join(' ');
  };

  const renderTransformedImage = async (): Promise<string | undefined> => {
    if (!imageDataUrl) return undefined;
    return new Promise((resolve) => {
      const img = new Image();
      img.onload = () => {
        const canvas = document.createElement('canvas');
        let sx = 0;
        let sy = 0;
        let sw = img.width;
        let sh = img.height;

        if (cropRatio !== 'Original') {
          const targetAspect = cropRatio === 'Square' ? 1 : 4 / 5;
          const currentAspect = sw / sh;
          if (currentAspect > targetAspect) {
            const newW = Math.round(sh * targetAspect);
            sx = Math.round((sw - newW) / 2);
            sw = newW;
          } else {
            const newH = Math.round(sw / targetAspect);
            sy = Math.round((sh - newH) / 2);
            sh = newH;
          }
        }

        const maxDim = 960;
        const scale = Math.min(1, maxDim / Math.max(sw, sh));
        canvas.width = Math.round(sw * scale);
        canvas.height = Math.round(sh * scale);

        const ctx = canvas.getContext('2d');
        if (!ctx) {
          resolve(imageDataUrl);
          return;
        }
        ctx.filter = getCssFilter();
        ctx.drawImage(img, sx, sy, sw, sh, 0, 0, canvas.width, canvas.height);
        resolve(canvas.toDataURL('image/jpeg', 0.88));
      };
      img.onerror = () => resolve(imageDataUrl);
      img.src = imageDataUrl;
    });
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!caption.trim() && !imageDataUrl && !videoName) return;
    const finalImageUrl = await renderTransformedImage();

    if (proofLink) {
      const [linkedType, linkedId] = proofLink.split(':') as [
        'plan' | 'challenge' | 'goal',
        string
      ];
      submitActivityProof({
        linkedType,
        linkedId,
        text: caption.trim() || 'Completed activity proof!',
        imageUrl: finalImageUrl,
        locationTag: locationTag.trim() || undefined,
      });
    } else {
      addMoment({
        text: caption.trim(),
        imageUrl: finalImageUrl,
        videoName: videoName ?? undefined,
      });
    }
    onClose();
  };

  return (
    <div className="fixed inset-0 z-50 flex items-end sm:items-center justify-center bg-black/50 backdrop-blur-[2px]">
      <input
        ref={fileInputRef}
        type="file"
        accept="image/*,video/*"
        onChange={handleFilePicked}
        className="hidden"
      />
      <input
        ref={cameraInputRef}
        type="file"
        accept="image/*"
        capture="environment"
        onChange={handleFilePicked}
        className="hidden"
      />

      {isEditingImage && imageDataUrl ? (
        <div className="w-full h-full sm:h-auto sm:max-h-[90vh] sm:max-w-lg bg-black text-white sm:rounded-3xl flex flex-col overflow-hidden">
          <div className="flex items-center justify-between px-4 py-3 border-b border-white/10">
            <h3 className="text-[17px] font-semibold">Edit photo</h3>
            <button
              type="button"
              onClick={() => {
                setImageDataUrl(null);
                setIsEditingImage(false);
              }}
              className="w-8 h-8 rounded-lg bg-white/15 flex items-center justify-center hover:bg-white/25 cursor-pointer"
            >
              <X className="w-4 h-4" />
            </button>
          </div>

          <div className="flex-1 flex items-center justify-center p-4 min-h-[260px] bg-black overflow-hidden">
            <div
              className={`overflow-hidden rounded-xl transition-all ${
                cropRatio === 'Square'
                  ? 'aspect-square w-64'
                  : cropRatio === '4:5'
                  ? 'aspect-[4/5] w-60'
                  : 'max-h-[320px] w-full flex justify-center'
              }`}
            >
              <img
                src={imageDataUrl}
                alt="Preview"
                style={{ filter: getCssFilter() }}
                className="w-full h-full object-cover rounded-xl"
              />
            </div>
          </div>

          <div className="bg-zinc-900 p-4 space-y-4">
            <div className="grid grid-cols-2 gap-3 text-[12px]">
              <label className="space-y-1">
                <span className="flex items-center gap-1.5 text-white/80">
                  <Sun className="w-3.5 h-3.5" /> Brightness ({brightness}%)
                </span>
                <input
                  type="range"
                  min={50}
                  max={150}
                  value={brightness}
                  onChange={(e) => setBrightness(Number(e.target.value))}
                  className="w-full accent-[#E8445A]"
                />
              </label>
              <label className="space-y-1">
                <span className="flex items-center gap-1.5 text-white/80">
                  <Contrast className="w-3.5 h-3.5" /> Contrast ({contrast}%)
                </span>
                <input
                  type="range"
                  min={50}
                  max={150}
                  value={contrast}
                  onChange={(e) => setContrast(Number(e.target.value))}
                  className="w-full accent-[#E8445A]"
                />
              </label>
            </div>

            <div className="flex items-center justify-between gap-2 flex-wrap">
              <div className="flex items-center gap-1.5">
                <Crop className="w-3.5 h-3.5 text-white/60" />
                {(['Original', 'Square', '4:5'] as CropRatio[]).map((ratio) => (
                  <button
                    key={ratio}
                    type="button"
                    onClick={() => setCropRatio(ratio)}
                    className={`px-2.5 py-1 rounded-lg text-[11px] font-medium cursor-pointer ${
                      cropRatio === ratio
                        ? 'bg-[#E8445A] text-white'
                        : 'bg-white/10 text-white/75'
                    }`}
                  >
                    {ratio}
                  </button>
                ))}
              </div>
              <div className="flex items-center gap-1.5">
                <Sliders className="w-3.5 h-3.5 text-white/60" />
                {(['None', 'Warm', 'Cool', 'Mono'] as FilterOption[]).map((f) => (
                  <button
                    key={f}
                    type="button"
                    onClick={() => setFilter(f)}
                    className={`px-2.5 py-1 rounded-lg text-[11px] font-medium cursor-pointer ${
                      filter === f
                        ? 'bg-[#9B59B6] text-white'
                        : 'bg-white/10 text-white/75'
                    }`}
                  >
                    {f}
                  </button>
                ))}
              </div>
            </div>

            <button
              type="button"
              onClick={() => setIsEditingImage(false)}
              className="w-full py-3 rounded-xl bg-[#E8445A] hover:bg-[#d6384d] text-white font-semibold text-[15px] cursor-pointer"
            >
              Proceed
            </button>
          </div>
        </div>
      ) : (
        <form
          onSubmit={handleSubmit}
          className="w-full sm:max-w-lg bg-white rounded-t-[28px] sm:rounded-[28px] p-6 space-y-4 shadow-2xl max-h-[90vh] overflow-y-auto"
        >
          <div className="flex items-center justify-between">
            <h3 className="text-[22px] font-extrabold text-[#1A1A2E]">
              {imageDataUrl || videoName ? 'Share your moment' : 'Add a moment'}
            </h3>
            <button
              type="button"
              onClick={onClose}
              className="w-8 h-8 rounded-full bg-[#F5F5F5] flex items-center justify-center text-[#6B7280] hover:bg-[#EAEAEA] cursor-pointer"
            >
              <X className="w-4 h-4" />
            </button>
          </div>

          {imageDataUrl ? (
            <div className="flex flex-col items-center gap-3">
              <div className="relative w-56 h-56 rounded-2xl overflow-hidden shadow-md">
                <img
                  src={imageDataUrl}
                  alt="Selected moment"
                  style={{ filter: getCssFilter() }}
                  className="w-full h-full object-cover"
                />
                <button
                  type="button"
                  onClick={() => setImageDataUrl(null)}
                  className="absolute top-2 right-2 w-8 h-8 rounded-full bg-black/80 text-white flex items-center justify-center cursor-pointer"
                >
                  <X className="w-4 h-4" />
                </button>
              </div>
              <button
                type="button"
                onClick={() => setIsEditingImage(true)}
                className="px-5 py-1.5 rounded-xl border border-[#E0E0E0] text-[13px] font-semibold text-[#1A1A2E] hover:bg-[#FAFAFA] cursor-pointer"
              >
                Edit
              </button>
            </div>
          ) : videoName ? (
            <div className="flex items-center justify-between p-4 rounded-2xl bg-[#9E9E9E]/10">
              <div className="flex items-center gap-3">
                <Video className="w-6 h-6 text-[#9B59B6]" />
                <span className="text-[13px] font-medium text-[#1A1A2E] truncate max-w-[240px]">
                  {videoName}
                </span>
              </div>
              <button
                type="button"
                onClick={() => setVideoName(null)}
                className="p-1 text-[#6B7280] cursor-pointer"
              >
                <X className="w-4 h-4" />
              </button>
            </div>
          ) : (
            <div className="grid grid-cols-2 gap-3">
              <button
                type="button"
                onClick={() => cameraInputRef.current?.click()}
                className="h-16 rounded-[14px] bg-[#E8445A]/[0.08] border border-[#E8445A]/30 flex items-center justify-center gap-2 text-[#E8445A] font-semibold text-[14px] hover:bg-[#E8445A]/[0.12] cursor-pointer"
              >
                <Camera className="w-5 h-5" />
                <span>Camera</span>
              </button>
              <button
                type="button"
                onClick={() => fileInputRef.current?.click()}
                className="h-16 rounded-[14px] bg-[#9B59B6]/[0.08] border border-[#9B59B6]/30 flex items-center justify-center gap-2 text-[#9B59B6] font-semibold text-[14px] hover:bg-[#9B59B6]/[0.12] cursor-pointer"
              >
                <ImagePlus className="w-5 h-5" />
                <span>Gallery</span>
              </button>
            </div>
          )}

          {/* Optional Activity Proof Attachment */}
          {linkableItems.length > 0 && (
            <div className="space-y-2 p-3 rounded-xl bg-[#FFF5F6] border border-[#E8445A]/15">
              <label className="flex items-center gap-1.5 text-[12px] font-semibold text-[#E8445A]">
                <ShieldCheck className="w-4 h-4" />
                <span>Attach as Activity / Challenge / Goal Proof (Optional)</span>
              </label>
              <select
                value={proofLink}
                onChange={(e) => setProofLink(e.target.value)}
                className="w-full px-3 py-2 rounded-lg bg-white border border-[#E0E0E0] text-[13px] text-[#1A1A2E]"
              >
                <option value="">Regular Moment (No activity linked)</option>
                {linkableItems.map((item) => (
                  <option key={item.value} value={item.value}>
                    {item.label}
                  </option>
                ))}
              </select>
              {proofLink && (
                <div className="relative">
                  <MapPin className="w-3.5 h-3.5 text-[#9E9E9E] absolute left-3 top-1/2 -translate-y-1/2" />
                  <input
                    type="text"
                    value={locationTag}
                    onChange={(e) => setLocationTag(e.target.value)}
                    placeholder="Check-in spot (e.g. Home Kitchen)"
                    className="w-full pl-8 pr-3 py-2 rounded-lg bg-white border border-[#E0E0E0] text-[12px]"
                  />
                </div>
              )}
            </div>
          )}

          <textarea
            value={caption}
            onChange={(e) => setCaption(e.target.value)}
            rows={3}
            placeholder="Write a caption..."
            className="w-full p-3.5 text-[14px] rounded-xl border border-[#E0E0E0] focus:outline-none focus:border-[#4A4A4A] resize-none"
          />

          <button
            type="submit"
            disabled={!caption.trim() && !imageDataUrl && !videoName}
            className="w-full py-3 rounded-xl bg-[#E8445A] hover:bg-[#d6384d] disabled:opacity-50 text-white font-semibold text-[15px] transition-colors cursor-pointer"
          >
            {imageDataUrl || videoName ? 'Upload' : 'Post moment'}
          </button>
        </form>
      )}
    </div>
  );
};
