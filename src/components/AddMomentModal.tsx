import React, { useRef, useState } from 'react';
import {
  Camera,
  ImagePlus,
  Plus,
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
import { Moment } from '../types';

interface AddMomentModalProps {
  onClose: () => void;
  initialMoment?: Moment;
}

type FilterOption =
  | 'None'
  | 'Warm'
  | 'Cool'
  | 'Vivid'
  | 'Rose'
  | 'Vintage'
  | 'Fade'
  | 'Mono';
type CropRatio = 'Original' | 'Square' | '4:5' | '16:9' | 'Custom';
type EditToolTab = 'crop' | 'brightness' | 'contrast' | 'filters';

interface CropRect {
  x: number;
  y: number;
  w: number;
  h: number;
}

const DEFAULT_CUSTOM_CROP: CropRect = { x: 0.06, y: 0.06, w: 0.88, h: 0.88 };

const FILTER_OPTIONS: { value: FilterOption; label: string }[] = [
  { value: 'None', label: 'original' },
  { value: 'Warm', label: 'warm' },
  { value: 'Cool', label: 'cool' },
  { value: 'Vivid', label: 'vivid' },
  { value: 'Rose', label: 'rose' },
  { value: 'Vintage', label: 'vintage' },
  { value: 'Fade', label: 'fade' },
  { value: 'Mono', label: 'mono' },
];

interface MomentDraftImage {
  id: string;
  originalUrl: string;
  editedUrl: string;
  brightness: number;
  contrast: number;
  filter: FilterOption;
  cropRatio: CropRatio;
  customCrop?: CropRect;
}

export const AddMomentModal: React.FC<AddMomentModalProps> = ({
  onClose,
  initialMoment,
}) => {
  const {
    addMoment,
    updateMoment,
    submitActivityProof,
    showToast,
    activeRole,
    plans,
    challenges,
    lifeGoals,
  } = useApp();
  const fileInputRef = useRef<HTMLInputElement>(null);
  const cameraInputRef = useRef<HTMLInputElement>(null);
  const addAnotherImageInputRef = useRef<HTMLInputElement>(null);

  const initialImageUrls = initialMoment
    ? initialMoment.imageUrls && initialMoment.imageUrls.length > 0
      ? initialMoment.imageUrls
      : initialMoment.imageUrl
      ? [initialMoment.imageUrl]
      : []
    : [];

  const [caption, setCaption] = useState(initialMoment?.text ?? '');
  const [images, setImages] = useState<MomentDraftImage[]>(() =>
    initialImageUrls.map((url, idx) => ({
      id: `init-${idx}-${Date.now()}`,
      originalUrl: url,
      editedUrl: url,
      brightness: 100,
      contrast: 100,
      filter: 'None',
      cropRatio: 'Original',
    }))
  );
  const [videoUrl, setVideoUrl] = useState<string | null>(
    initialMoment?.videoUrl ?? null
  );
  const [videoName, setVideoName] = useState<string | null>(
    initialMoment?.videoName ?? null
  );
  const [editingDraft, setEditingDraft] = useState<MomentDraftImage | null>(null);
  const [editingExistingId, setEditingExistingId] = useState<string | null>(null);
  const [editingNaturalRatio, setEditingNaturalRatio] = useState<number>(1);
  const [activeEditTool, setActiveEditTool] = useState<EditToolTab>('crop');
  const cropBoxRef = useRef<HTMLDivElement>(null);

  // Optional Activity Proof Linkage
  const [proofLink, setProofLink] = useState<string>(
    initialMoment?.linkedType && initialMoment?.linkedId
      ? `${initialMoment.linkedType}:${initialMoment.linkedId}`
      : ''
  );
  const [locationTag, setLocationTag] = useState<string>(
    initialMoment?.proofLocation ?? ''
  );

  const existingLinkValue =
    initialMoment?.linkedType && initialMoment?.linkedId
      ? `${initialMoment.linkedType}:${initialMoment.linkedId}`
      : '';

  const linkableItems = [
    ...plans
      .filter(
        (p) =>
          (!p.isRequest && p.proofStatus !== 'verified') ||
          existingLinkValue === `plan:${p.id}`
      )
      .map((p) => ({ value: `plan:${p.id}`, label: `Plan · ${p.title}` })),
    ...challenges
      .filter(
        (c) =>
          (c.status === 'accepted' && c.proofStatus !== 'verified') ||
          existingLinkValue === `challenge:${c.id}`
      )
      .map((c) => ({ value: `challenge:${c.id}`, label: `Challenge · ${c.title}` })),
    ...lifeGoals
      .filter(
        (g) =>
          g.status !== 'achieved' || existingLinkValue === `goal:${g.id}`
      )
      .map((g) => ({ value: `goal:${g.id}`, label: `Life Goal · ${g.title}` })),
  ];

  const getCssFilter = (
    brightness: number,
    contrast: number,
    filter: FilterOption
  ) => {
    const parts = [`brightness(${brightness}%)`, `contrast(${contrast}%)`];
    if (filter === 'Warm') parts.push('sepia(28%) saturate(135%)');
    if (filter === 'Cool') parts.push('hue-rotate(15deg) saturate(112%)');
    if (filter === 'Vivid') parts.push('saturate(155%) contrast(108%)');
    if (filter === 'Rose') parts.push('sepia(14%) hue-rotate(-14deg) saturate(130%)');
    if (filter === 'Vintage') parts.push('sepia(45%) contrast(94%) brightness(104%) saturate(85%)');
    if (filter === 'Fade') parts.push('contrast(84%) brightness(108%) saturate(80%)');
    if (filter === 'Mono') parts.push('grayscale(100%)');
    return parts.join(' ');
  };

  const renderTransformedImage = async (
    draft: MomentDraftImage
  ): Promise<string> => {
    return new Promise((resolve) => {
      const img = new Image();
      if (draft.originalUrl.startsWith('http')) {
        img.crossOrigin = 'anonymous';
      }
      img.onload = () => {
        try {
          const canvas = document.createElement('canvas');
          let sx = 0;
          let sy = 0;
          let sw = img.width;
          let sh = img.height;

          if (draft.cropRatio === 'Custom') {
            const c = draft.customCrop ?? DEFAULT_CUSTOM_CROP;
            sx = Math.round(c.x * img.width);
            sy = Math.round(c.y * img.height);
            sw = Math.max(1, Math.round(c.w * img.width));
            sh = Math.max(1, Math.round(c.h * img.height));
          } else if (draft.cropRatio !== 'Original') {
            const targetAspect =
              draft.cropRatio === 'Square'
                ? 1
                : draft.cropRatio === '16:9'
                ? 16 / 9
                : 4 / 5;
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
            resolve(draft.originalUrl);
            return;
          }
          ctx.filter = getCssFilter(draft.brightness, draft.contrast, draft.filter);
          ctx.drawImage(img, sx, sy, sw, sh, 0, 0, canvas.width, canvas.height);
          resolve(canvas.toDataURL('image/jpeg', 0.88));
        } catch {
          resolve(draft.originalUrl);
        }
      };
      img.onerror = () => resolve(draft.originalUrl);
      img.src = draft.originalUrl;
    });
  };

  const MAX_IMAGES = 8;

  const readFileAsDataUrl = (file: File): Promise<string | null> =>
    new Promise((resolve) => {
      const reader = new FileReader();
      reader.onload = () =>
        resolve(typeof reader.result === 'string' ? reader.result : null);
      reader.onerror = () => resolve(null);
      reader.readAsDataURL(file);
    });

  const handleFilePicked = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const picked = Array.from(e.target.files ?? []);
    e.target.value = '';
    if (picked.length === 0) return;

    const isVideoFile = (f: File) =>
      f.type.startsWith('video/') ||
      /\.(mp4|mov|m4v|webm|avi|mkv|3gp|ogv)$/i.test(f.name);
    const isImageFile = (f: File) =>
      f.type.startsWith('image/') ||
      /\.(jpe?g|png|gif|webp|heic|heif|bmp|svg)$/i.test(f.name);

    const videoFiles = picked.filter(isVideoFile);
    const pickedImages = picked.filter((f) => !isVideoFile(f) && isImageFile(f));

    if (videoFiles.length > 0) {
      if (images.length > 0) {
        showToast('Remove selected photos first to attach 1 video.', 'info');
        return;
      }
      if (videoUrl || videoName) {
        showToast('Only 1 video is allowed per moment.', 'info');
        return;
      }
      if (videoFiles.length > 1 || pickedImages.length > 0) {
        showToast('Only 1 video is allowed per moment.', 'info');
      }
      const chosenVideo = videoFiles[0];
      const objectUrl = URL.createObjectURL(chosenVideo);
      setVideoUrl(objectUrl);
      setVideoName(chosenVideo.name);
      setImages([]);
      setEditingDraft(null);
      setEditingExistingId(null);
      return;
    }

    const remaining = MAX_IMAGES - images.length;
    if (remaining <= 0) return;

    const imageFiles = pickedImages.slice(0, remaining);
    if (imageFiles.length === 0) return;

    const dataUrls = (await Promise.all(imageFiles.map(readFileAsDataUrl))).filter(
      (u): u is string => u !== null
    );
    if (dataUrls.length === 0) return;

    if (dataUrls.length === 1 && images.length === 0) {
      const draft: MomentDraftImage = {
        id: `img-${Date.now()}-${Math.random().toString(36).slice(2, 6)}`,
        originalUrl: dataUrls[0],
        editedUrl: dataUrls[0],
        brightness: 100,
        contrast: 100,
        filter: 'None',
        cropRatio: 'Original',
      };
      setVideoUrl(null);
      setVideoName(null);
      setEditingExistingId(null);
      setEditingNaturalRatio(1);
      setActiveEditTool('crop');
      setEditingDraft(draft);
      return;
    }

    const drafts: MomentDraftImage[] = dataUrls.map((url, idx) => ({
      id: `img-${Date.now()}-${idx}-${Math.random().toString(36).slice(2, 6)}`,
      originalUrl: url,
      editedUrl: url,
      brightness: 100,
      contrast: 100,
      filter: 'None',
      cropRatio: 'Original',
    }));
    setVideoUrl(null);
    setVideoName(null);
    setImages((prev) => [...prev, ...drafts].slice(0, MAX_IMAGES));
  };

  const handleProceedEdit = async () => {
    if (!editingDraft) return;
    const rendered = await renderTransformedImage(editingDraft);
    const finalized: MomentDraftImage = {
      ...editingDraft,
      editedUrl: rendered,
    };

    if (editingExistingId) {
      setImages((prev) =>
        prev.map((img) => (img.id === editingExistingId ? finalized : img))
      );
    } else {
      setImages((prev) => [...prev, finalized]);
    }
    setEditingDraft(null);
    setEditingExistingId(null);
  };

  type CropDragHandle = 'move' | 'nw' | 'ne' | 'sw' | 'se' | 'n' | 's' | 'w' | 'e';

  const startCropDrag = (
    e: React.PointerEvent<HTMLElement>,
    handle: CropDragHandle
  ) => {
    e.preventDefault();
    e.stopPropagation();
    const container = cropBoxRef.current;
    if (!container || !editingDraft) return;
    const rect = container.getBoundingClientRect();
    if (rect.width <= 0 || rect.height <= 0) return;

    const startX = e.clientX;
    const startY = e.clientY;
    const init = editingDraft.customCrop ?? DEFAULT_CUSTOM_CROP;
    const initLeft = init.x;
    const initTop = init.y;
    const initRight = init.x + init.w;
    const initBottom = init.y + init.h;
    const MIN_SIZE = 0.16;

    const onMove = (ev: PointerEvent) => {
      const dx = (ev.clientX - startX) / rect.width;
      const dy = (ev.clientY - startY) / rect.height;

      let l = initLeft;
      let t = initTop;
      let r = initRight;
      let b = initBottom;

      if (handle === 'move') {
        const w = initRight - initLeft;
        const h = initBottom - initTop;
        l = Math.max(0, Math.min(1 - w, initLeft + dx));
        t = Math.max(0, Math.min(1 - h, initTop + dy));
        r = l + w;
        b = t + h;
      } else {
        if (handle.includes('w')) {
          l = Math.max(0, Math.min(initRight - MIN_SIZE, initLeft + dx));
        }
        if (handle.includes('e')) {
          r = Math.min(1, Math.max(initLeft + MIN_SIZE, initRight + dx));
        }
        if (handle.includes('n')) {
          t = Math.max(0, Math.min(initBottom - MIN_SIZE, initTop + dy));
        }
        if (handle.includes('s')) {
          b = Math.min(1, Math.max(initTop + MIN_SIZE, initBottom + dy));
        }
      }

      setEditingDraft((prev) =>
        prev
          ? {
              ...prev,
              customCrop: { x: l, y: t, w: r - l, h: b - t },
            }
          : null
      );
    };

    const onUp = () => {
      window.removeEventListener('pointermove', onMove);
      window.removeEventListener('pointerup', onUp);
      window.removeEventListener('pointercancel', onUp);
    };

    window.addEventListener('pointermove', onMove);
    window.addEventListener('pointerup', onUp);
    window.addEventListener('pointercancel', onUp);
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!caption.trim() && images.length === 0 && !videoUrl && !videoName) return;
    const finalUrls = images.map((img) => img.editedUrl);
    const primaryUrl = finalUrls[0];

    if (initialMoment) {
      let linkedType: 'plan' | 'challenge' | 'goal' | undefined;
      let linkedId: string | undefined;
      let linkedTitle: string | undefined;

      if (proofLink) {
        const [t, id] = proofLink.split(':') as ['plan' | 'challenge' | 'goal', string];
        linkedType = t;
        linkedId = id;
        if (t === 'plan') {
          linkedTitle = plans.find((p) => p.id === id)?.title ?? initialMoment.linkedTitle ?? 'Plan';
        } else if (t === 'challenge') {
          linkedTitle = challenges.find((c) => c.id === id)?.title ?? initialMoment.linkedTitle ?? 'Challenge';
        } else {
          linkedTitle = lifeGoals.find((g) => g.id === id)?.title ?? initialMoment.linkedTitle ?? 'Life Goal';
        }
      }

      const sameLink =
        proofLink &&
        initialMoment.linkedType === linkedType &&
        initialMoment.linkedId === linkedId;

      const stamp = new Date().toLocaleString([], {
        month: 'short',
        day: 'numeric',
        hour: '2-digit',
        minute: '2-digit',
      });

      updateMoment(initialMoment.id, {
        text: caption.trim(),
        imageUrl: primaryUrl,
        imageUrls: finalUrls.length > 0 ? finalUrls : undefined,
        videoUrl: videoUrl ?? undefined,
        videoName: videoName ?? undefined,
        linkedType,
        linkedId,
        linkedTitle,
        proofStatus: proofLink
          ? sameLink && initialMoment.proofStatus
            ? initialMoment.proofStatus
            : 'pending_verification'
          : undefined,
        proofSubmittedBy: proofLink
          ? sameLink && initialMoment.proofSubmittedBy
            ? initialMoment.proofSubmittedBy
            : activeRole
          : undefined,
        proofTimestamp: proofLink
          ? sameLink && initialMoment.proofTimestamp
            ? initialMoment.proofTimestamp
            : stamp
          : undefined,
        proofLocation: proofLink
          ? locationTag.trim() || 'Checked in together'
          : undefined,
      });
      onClose();
      return;
    }

    if (proofLink) {
      const [linkedType, linkedId] = proofLink.split(':') as [
        'plan' | 'challenge' | 'goal',
        string
      ];
      submitActivityProof({
        linkedType,
        linkedId,
        text: caption.trim() || 'Completed activity proof!',
        imageUrl: primaryUrl,
        imageUrls: finalUrls.length > 0 ? finalUrls : undefined,
        videoUrl: videoUrl ?? undefined,
        videoName: videoName ?? undefined,
        locationTag: locationTag.trim() || undefined,
      });
    } else {
      addMoment({
        text: caption.trim(),
        imageUrl: primaryUrl,
        imageUrls: finalUrls.length > 0 ? finalUrls : undefined,
        videoUrl: videoUrl ?? undefined,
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
        multiple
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
      <input
        ref={addAnotherImageInputRef}
        type="file"
        accept="image/*"
        multiple
        onChange={handleFilePicked}
        className="hidden"
      />

      {editingDraft ? (
        <div className="w-full h-full sm:h-auto sm:max-h-[90vh] sm:max-w-lg bg-black text-white sm:rounded-3xl flex flex-col overflow-hidden">
          <div className="flex items-center justify-between px-4 py-3 border-b border-white/10">
            <h3 className="text-[17px] font-semibold">Edit photo</h3>
            <button
              type="button"
              onClick={() => {
                setEditingDraft(null);
                setEditingExistingId(null);
              }}
              className="w-8 h-8 rounded-lg bg-white/15 flex items-center justify-center hover:bg-white/25 cursor-pointer"
            >
              <X className="w-4 h-4" />
            </button>
          </div>

          {(() => {
            const isCustomCropActive =
              editingDraft.cropRatio === 'Custom' && activeEditTool === 'crop';
            const customRect = editingDraft.customCrop ?? DEFAULT_CUSTOM_CROP;
            const targetRatio = isCustomCropActive
              ? editingNaturalRatio
              : editingDraft.cropRatio === 'Custom'
              ? (customRect.w * editingNaturalRatio) / Math.max(0.01, customRect.h)
              : editingDraft.cropRatio === 'Square'
              ? 1
              : editingDraft.cropRatio === '4:5'
              ? 4 / 5
              : editingDraft.cropRatio === '16:9'
              ? 16 / 9
              : editingNaturalRatio;
            const filterCss = getCssFilter(
              editingDraft.brightness,
              editingDraft.contrast,
              editingDraft.filter
            );

            return (
              <div className="flex-1 flex items-center justify-center p-4 min-h-[280px] bg-black overflow-hidden">
                <div
                  ref={cropBoxRef}
                  style={{
                    aspectRatio: `${targetRatio}`,
                    width: `min(100%, ${Math.round(260 * targetRatio)}px)`,
                  }}
                  className="relative overflow-hidden rounded-xl transition-all duration-150 bg-zinc-950 select-none"
                >
                  {editingDraft.cropRatio === 'Custom' && !isCustomCropActive ? (
                    <img
                      src={editingDraft.originalUrl}
                      alt="Preview"
                      onLoad={(e) => {
                        const el = e.currentTarget;
                        if (el.naturalWidth > 0 && el.naturalHeight > 0) {
                          setEditingNaturalRatio(el.naturalWidth / el.naturalHeight);
                        }
                      }}
                      style={{
                        filter: filterCss,
                        width: `${100 / customRect.w}%`,
                        height: `${100 / customRect.h}%`,
                        maxWidth: 'none',
                        transform: `translate(-${customRect.x * 100}%, -${
                          customRect.y * 100
                        }%)`,
                      }}
                      className="block object-cover"
                    />
                  ) : (
                    <img
                      src={editingDraft.originalUrl}
                      alt="Preview"
                      onLoad={(e) => {
                        const el = e.currentTarget;
                        if (el.naturalWidth > 0 && el.naturalHeight > 0) {
                          setEditingNaturalRatio(el.naturalWidth / el.naturalHeight);
                        }
                      }}
                      style={{ filter: filterCss }}
                      className="w-full h-full object-cover"
                    />
                  )}

                  {isCustomCropActive && (
                    <>
                      {/* Darkened regions outside crop rectangle */}
                      <div
                        style={{
                          left: 0,
                          right: 0,
                          top: 0,
                          height: `${customRect.y * 100}%`,
                        }}
                        className="absolute bg-black/55 pointer-events-none"
                      />
                      <div
                        style={{
                          left: 0,
                          right: 0,
                          bottom: 0,
                          height: `${Math.max(0, 1 - customRect.y - customRect.h) * 100}%`,
                        }}
                        className="absolute bg-black/55 pointer-events-none"
                      />
                      <div
                        style={{
                          left: 0,
                          top: `${customRect.y * 100}%`,
                          height: `${customRect.h * 100}%`,
                          width: `${customRect.x * 100}%`,
                        }}
                        className="absolute bg-black/55 pointer-events-none"
                      />
                      <div
                        style={{
                          right: 0,
                          top: `${customRect.y * 100}%`,
                          height: `${customRect.h * 100}%`,
                          width: `${Math.max(0, 1 - customRect.x - customRect.w) * 100}%`,
                        }}
                        className="absolute bg-black/55 pointer-events-none"
                      />

                      {/* Draggable crop frame + cutters */}
                      <div
                        onPointerDown={(e) => startCropDrag(e, 'move')}
                        style={{
                          left: `${customRect.x * 100}%`,
                          top: `${customRect.y * 100}%`,
                          width: `${customRect.w * 100}%`,
                          height: `${customRect.h * 100}%`,
                          touchAction: 'none',
                        }}
                        className="absolute border-[1.5px] border-white cursor-move"
                      >
                        {/* Rule-of-thirds grid */}
                        <div className="absolute inset-0 grid grid-cols-3 grid-rows-3 pointer-events-none">
                          <div className="border-r border-b border-white/25" />
                          <div className="border-r border-b border-white/25" />
                          <div className="border-b border-white/25" />
                          <div className="border-r border-b border-white/25" />
                          <div className="border-r border-b border-white/25" />
                          <div className="border-b border-white/25" />
                          <div className="border-r border-white/25" />
                          <div className="border-r border-white/25" />
                          <div />
                        </div>

                        {/* Corner cutters */}
                        <div
                          onPointerDown={(e) => startCropDrag(e, 'nw')}
                          style={{ touchAction: 'none' }}
                          className="absolute left-0 top-0 w-6 h-6 cursor-nwse-resize flex items-start justify-start"
                        >
                          <span className="w-3.5 h-3.5 border-t-[3px] border-l-[3px] border-white block" />
                        </div>
                        <div
                          onPointerDown={(e) => startCropDrag(e, 'ne')}
                          style={{ touchAction: 'none' }}
                          className="absolute right-0 top-0 w-6 h-6 cursor-nesw-resize flex items-start justify-end"
                        >
                          <span className="w-3.5 h-3.5 border-t-[3px] border-r-[3px] border-white block" />
                        </div>
                        <div
                          onPointerDown={(e) => startCropDrag(e, 'sw')}
                          style={{ touchAction: 'none' }}
                          className="absolute left-0 bottom-0 w-6 h-6 cursor-nesw-resize flex items-end justify-start"
                        >
                          <span className="w-3.5 h-3.5 border-b-[3px] border-l-[3px] border-white block" />
                        </div>
                        <div
                          onPointerDown={(e) => startCropDrag(e, 'se')}
                          style={{ touchAction: 'none' }}
                          className="absolute right-0 bottom-0 w-6 h-6 cursor-nwse-resize flex items-end justify-end"
                        >
                          <span className="w-3.5 h-3.5 border-b-[3px] border-r-[3px] border-white block" />
                        </div>

                        {/* Edge cutters */}
                        <div
                          onPointerDown={(e) => startCropDrag(e, 'n')}
                          style={{ touchAction: 'none' }}
                          className="absolute left-1/2 -translate-x-1/2 top-0 w-10 h-4 cursor-ns-resize flex items-start justify-center"
                        >
                          <span className="w-5 h-[3px] rounded-full bg-white block" />
                        </div>
                        <div
                          onPointerDown={(e) => startCropDrag(e, 's')}
                          style={{ touchAction: 'none' }}
                          className="absolute left-1/2 -translate-x-1/2 bottom-0 w-10 h-4 cursor-ns-resize flex items-end justify-center"
                        >
                          <span className="w-5 h-[3px] rounded-full bg-white block" />
                        </div>
                        <div
                          onPointerDown={(e) => startCropDrag(e, 'w')}
                          style={{ touchAction: 'none' }}
                          className="absolute top-1/2 -translate-y-1/2 left-0 w-4 h-10 cursor-ew-resize flex items-center justify-start"
                        >
                          <span className="w-[3px] h-5 rounded-full bg-white block" />
                        </div>
                        <div
                          onPointerDown={(e) => startCropDrag(e, 'e')}
                          style={{ touchAction: 'none' }}
                          className="absolute top-1/2 -translate-y-1/2 right-0 w-4 h-10 cursor-ew-resize flex items-center justify-end"
                        >
                          <span className="w-[3px] h-5 rounded-full bg-white block" />
                        </div>
                      </div>
                    </>
                  )}
                </div>
              </div>
            );
          })()}

          <div className="bg-zinc-900 p-4 space-y-3.5">
            {/* Active Adjustment Area */}
            <div className="min-h-[58px] flex flex-col justify-center">
              {activeEditTool === 'crop' && (
                <div className="flex items-center justify-center gap-2 flex-wrap">
                  {(
                    [
                      { value: 'Original', label: 'Original' },
                      { value: 'Square', label: '1:1' },
                      { value: '4:5', label: '4:5' },
                      { value: '16:9', label: '16:9' },
                      { value: 'Custom', label: 'Custom' },
                    ] as { value: CropRatio; label: string }[]
                  ).map((ratio) => (
                    <button
                      key={ratio.value}
                      type="button"
                      onClick={() =>
                        setEditingDraft((prev) =>
                          prev
                            ? {
                                ...prev,
                                cropRatio: ratio.value,
                                customCrop:
                                  ratio.value === 'Custom'
                                    ? prev.customCrop ?? DEFAULT_CUSTOM_CROP
                                    : prev.customCrop,
                              }
                            : null
                        )
                      }
                      className={`px-3 py-1.5 rounded-lg text-[12px] font-medium cursor-pointer transition-colors ${
                        editingDraft.cropRatio === ratio.value
                          ? 'bg-[#E8445A] text-white'
                          : 'bg-white/10 text-white/75 hover:bg-white/15'
                      }`}
                    >
                      {ratio.label}
                    </button>
                  ))}
                </div>
              )}

              {activeEditTool === 'brightness' && (
                <div className="space-y-1.5 px-1">
                  <div className="flex items-center justify-between text-[12px] text-white/80">
                    <span className="flex items-center gap-1.5">
                      <Sun className="w-3.5 h-3.5" /> Brightness ({editingDraft.brightness}%)
                    </span>
                    {editingDraft.brightness !== 100 && (
                      <button
                        type="button"
                        onClick={() =>
                          setEditingDraft((prev) =>
                            prev ? { ...prev, brightness: 100 } : null
                          )
                        }
                        className="text-[11px] text-[#E8445A] hover:underline cursor-pointer"
                      >
                        Reset
                      </button>
                    )}
                  </div>
                  <input
                    type="range"
                    min={50}
                    max={150}
                    value={editingDraft.brightness}
                    onChange={(e) =>
                      setEditingDraft((prev) =>
                        prev ? { ...prev, brightness: Number(e.target.value) } : null
                      )
                    }
                    className="w-full accent-[#E8445A]"
                  />
                </div>
              )}

              {activeEditTool === 'contrast' && (
                <div className="space-y-1.5 px-1">
                  <div className="flex items-center justify-between text-[12px] text-white/80">
                    <span className="flex items-center gap-1.5">
                      <Contrast className="w-3.5 h-3.5" /> Contrast ({editingDraft.contrast}%)
                    </span>
                    {editingDraft.contrast !== 100 && (
                      <button
                        type="button"
                        onClick={() =>
                          setEditingDraft((prev) =>
                            prev ? { ...prev, contrast: 100 } : null
                          )
                        }
                        className="text-[11px] text-[#E8445A] hover:underline cursor-pointer"
                      >
                        Reset
                      </button>
                    )}
                  </div>
                  <input
                    type="range"
                    min={50}
                    max={150}
                    value={editingDraft.contrast}
                    onChange={(e) =>
                      setEditingDraft((prev) =>
                        prev ? { ...prev, contrast: Number(e.target.value) } : null
                      )
                    }
                    className="w-full accent-[#E8445A]"
                  />
                </div>
              )}

              {activeEditTool === 'filters' && (
                <div className="flex items-start gap-2.5 overflow-x-auto no-scrollbar py-0.5 px-0.5">
                  {FILTER_OPTIONS.map((f) => {
                    const selected = editingDraft.filter === f.value;
                    return (
                      <button
                        key={f.value}
                        type="button"
                        onClick={() =>
                          setEditingDraft((prev) =>
                            prev ? { ...prev, filter: f.value } : null
                          )
                        }
                        className="flex flex-col items-center gap-1 shrink-0 cursor-pointer group"
                      >
                        <div
                          className={`w-12 h-12 rounded-lg overflow-hidden border-2 transition-all ${
                            selected
                              ? 'border-[#E8445A] scale-[1.03]'
                              : 'border-white/15 group-hover:border-white/40'
                          }`}
                        >
                          <img
                            src={editingDraft.originalUrl}
                            alt={f.label}
                            style={{
                              filter: getCssFilter(100, 100, f.value),
                            }}
                            className="w-full h-full object-cover"
                          />
                        </div>
                        <span
                          className={`text-[10px] leading-none font-medium lowercase ${
                            selected ? 'text-[#E8445A]' : 'text-white/75'
                          }`}
                        >
                          {f.label}
                        </span>
                      </button>
                    );
                  })}
                </div>
              )}
            </div>

            {/* Gallery Tool Selector Tabs */}
            <div className="grid grid-cols-4 gap-2 pt-1 border-t border-white/10">
              {(
                [
                  { id: 'crop', label: 'Crop', Icon: Crop },
                  { id: 'brightness', label: 'Brightness', Icon: Sun },
                  { id: 'contrast', label: 'Contrast', Icon: Contrast },
                  { id: 'filters', label: 'Filters', Icon: Sliders },
                ] as const
              ).map(({ id, label, Icon }) => {
                const active = activeEditTool === id;
                return (
                  <button
                    key={id}
                    type="button"
                    onClick={() => setActiveEditTool(id)}
                    className={`py-2 rounded-xl flex flex-col items-center justify-center gap-1 text-[11px] font-medium transition-colors cursor-pointer ${
                      active
                        ? 'bg-white/15 text-[#E8445A]'
                        : 'text-white/70 hover:bg-white/10 hover:text-white'
                    }`}
                  >
                    <Icon className="w-4 h-4" />
                    <span>{label}</span>
                  </button>
                );
              })}
            </div>

            <button
              type="button"
              onClick={handleProceedEdit}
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
              {initialMoment
                ? 'Edit moment'
                : images.length > 0 || videoUrl || videoName
                ? 'Share your moment'
                : 'Add a moment'}
            </h3>
            <button
              type="button"
              onClick={onClose}
              className="w-8 h-8 rounded-full bg-[#F5F5F5] flex items-center justify-center text-[#6B7280] hover:bg-[#EAEAEA] cursor-pointer"
            >
              <X className="w-4 h-4" />
            </button>
          </div>

          {images.length > 0 ? (
            <div className="flex items-start gap-3 overflow-x-auto no-scrollbar pb-1">
              {images.map((img) => (
                <div
                  key={img.id}
                  className="flex flex-col items-center gap-2 shrink-0"
                >
                  <div className="relative w-44 h-44 rounded-2xl overflow-hidden shadow-md">
                    <img
                      src={img.editedUrl}
                      alt="Selected moment"
                      className="w-full h-full object-cover"
                    />
                    <button
                      type="button"
                      onClick={() =>
                        setImages((prev) => prev.filter((item) => item.id !== img.id))
                      }
                      aria-label="Remove image"
                      className="absolute top-2 right-2 w-7 h-7 rounded-full bg-black/80 text-white flex items-center justify-center cursor-pointer"
                    >
                      <X className="w-4 h-4" />
                    </button>
                  </div>
                  <button
                    type="button"
                    onClick={() => {
                      setEditingExistingId(img.id);
                      setEditingNaturalRatio(1);
                      setActiveEditTool('crop');
                      setEditingDraft({ ...img });
                    }}
                    className="px-4 py-1 rounded-xl border border-[#E0E0E0] text-[12px] font-semibold text-[#1A1A2E] hover:bg-[#FAFAFA] cursor-pointer"
                  >
                    Edit
                  </button>
                </div>
              ))}

              {/* Same-size Black Image Tab with Centered + Icon (hidden at max 8) */}
              {images.length < MAX_IMAGES && (
                <button
                  type="button"
                  onClick={() => addAnotherImageInputRef.current?.click()}
                  aria-label="Select another image"
                  className="w-44 h-44 shrink-0 rounded-2xl bg-black text-white flex items-center justify-center shadow-md hover:bg-zinc-900 active:scale-[0.98] transition-all cursor-pointer"
                >
                  <Plus className="w-10 h-10 text-white" strokeWidth={2.2} />
                </button>
              )}
            </div>
          ) : videoUrl || videoName ? (
            <div className="relative rounded-2xl overflow-hidden bg-black shadow-md">
              {videoUrl ? (
                <video
                  src={videoUrl}
                  controls
                  muted
                  playsInline
                  className="w-full h-52 object-cover bg-black"
                />
              ) : (
                <div className="flex items-center gap-3 p-4 bg-[#9E9E9E]/10">
                  <Video className="w-6 h-6 text-[#9B59B6]" />
                  <span className="text-[13px] font-medium text-[#1A1A2E] truncate max-w-[240px]">
                    {videoName}
                  </span>
                </div>
              )}
              <button
                type="button"
                onClick={() => {
                  setVideoUrl(null);
                  setVideoName(null);
                }}
                aria-label="Remove video"
                className="absolute top-2.5 right-2.5 w-7 h-7 rounded-full bg-black/80 text-white flex items-center justify-center cursor-pointer"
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
            disabled={!caption.trim() && images.length === 0 && !videoUrl && !videoName}
            className="w-full py-3 rounded-xl bg-[#E8445A] hover:bg-[#d6384d] disabled:opacity-50 text-white font-semibold text-[15px] transition-colors cursor-pointer"
          >
            {initialMoment
              ? 'Save changes'
              : images.length > 0 || videoUrl || videoName
              ? 'Upload'
              : 'Post moment'}
          </button>
        </form>
      )}
    </div>
  );
};
