import React, { useCallback, useEffect, useState } from 'react';
import { Delete, Heart, Lock } from 'lucide-react';
import { useApp } from '../context/AppContext';

export const PinLockScreen: React.FC = () => {
  const { unlockWithPin } = useApp();
  const [digits, setDigits] = useState('');
  const [error, setError] = useState('');

  const handleDigit = useCallback(
    (d: string) => {
      if (digits.length >= 4) return;
      const next = digits + d;
      setError('');
      setDigits(next);

      if (next.length === 4) {
        const ok = unlockWithPin(next);
        if (!ok) {
          window.setTimeout(() => {
            setError('Incorrect 4-digit PIN. Please try again.');
            setDigits('');
          }, 180);
        }
      }
    },
    [digits, unlockWithPin]
  );

  const handleBackspace = useCallback(() => {
    setError('');
    setDigits((prev) => prev.slice(0, -1));
  }, []);

  useEffect(() => {
    const onKeyDown = (e: KeyboardEvent) => {
      if (/^\d$/.test(e.key)) {
        handleDigit(e.key);
      } else if (e.key === 'Backspace') {
        handleBackspace();
      }
    };
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, [handleDigit, handleBackspace]);

  const keypad = ['1', '2', '3', '4', '5', '6', '7', '8', '9'];

  return (
    <div className="min-h-screen bg-[#FDF8F8] flex items-center justify-center p-4">
      <div className="w-full max-w-sm bg-white rounded-[28px] p-6 shadow-[0_12px_32px_rgba(232,68,90,0.14)] border border-[#FFF0F3] text-center space-y-6">
        <div className="flex flex-col items-center">
          <div className="relative w-16 h-16 rounded-2xl bg-gradient-to-br from-[#E8445A] to-[#9B59B6] text-white flex items-center justify-center shadow-[0_6px_16px_rgba(232,68,90,0.3)]">
            <Heart className="w-8 h-8" fill="currentColor" />
            <span className="absolute -bottom-1.5 -right-1.5 w-7 h-7 rounded-full bg-white text-[#E8445A] flex items-center justify-center shadow-sm border border-[#FFF0F3]">
              <Lock className="w-3.5 h-3.5" />
            </span>
          </div>
          <h1 className="text-[20px] font-extrabold text-[#1A1A2E] mt-4">
            Enter 4-Digit PIN
          </h1>
          <p className="text-[12px] text-[#6B7280] mt-1">
            Unlock CoupleMadness to view your shared space
          </p>
        </div>

        {/* 4 PIN Dots */}
        <div className="flex items-center justify-center gap-4 py-1">
          {[0, 1, 2, 3].map((idx) => {
            const filled = idx < digits.length;
            return (
              <div
                key={idx}
                className={`w-4 h-4 rounded-full transition-all duration-150 ${
                  error
                    ? 'bg-[#E74C3C]/30 border-2 border-[#E74C3C]'
                    : filled
                    ? 'bg-[#E8445A] scale-110 shadow-[0_0_8px_rgba(232,68,90,0.4)]'
                    : 'bg-[#F5E9EC] border border-[#E8445A]/25'
                }`}
              />
            );
          })}
        </div>

        {error ? (
          <p className="text-[12px] font-semibold text-[#E74C3C] -mt-2">
            {error}
          </p>
        ) : (
          <p className="text-[11px] text-[#9E9E9E] -mt-2">
            Tap digits below or type on your keyboard
          </p>
        )}

        {/* Numeric Keypad */}
        <div className="grid grid-cols-3 gap-3 max-w-[260px] mx-auto">
          {keypad.map((num) => (
            <button
              key={num}
              type="button"
              onClick={() => handleDigit(num)}
              className="h-14 rounded-2xl bg-[#FDF8F8] hover:bg-[#FFF0F3] active:scale-95 text-[20px] font-bold text-[#1A1A2E] border border-[#F3E6E9] transition-all cursor-pointer"
            >
              {num}
            </button>
          ))}

          <button
            type="button"
            onClick={() => {
              setError('');
              setDigits('');
            }}
            className="h-14 rounded-2xl text-[12px] font-semibold text-[#9E9E9E] hover:bg-[#FAFAFA] cursor-pointer"
          >
            Clear
          </button>

          <button
            type="button"
            onClick={() => handleDigit('0')}
            className="h-14 rounded-2xl bg-[#FDF8F8] hover:bg-[#FFF0F3] active:scale-95 text-[20px] font-bold text-[#1A1A2E] border border-[#F3E6E9] transition-all cursor-pointer"
          >
            0
          </button>

          <button
            type="button"
            onClick={handleBackspace}
            aria-label="Delete digit"
            className="h-14 rounded-2xl flex items-center justify-center text-[#6B7280] hover:bg-[#FAFAFA] active:scale-95 cursor-pointer"
          >
            <Delete className="w-5 h-5" />
          </button>
        </div>
      </div>
    </div>
  );
};
