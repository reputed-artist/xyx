import React from 'react';
import { BadgeStatus } from '../types';

interface StatusBadgeProps {
  label: string;
  status: BadgeStatus;
  size?: 'sm' | 'md';
}

const STYLE_MAP: Record<BadgeStatus, string> = {
  active: 'bg-[#27AE60]/12 text-[#27AE60]',
  pending: 'bg-[#F39C12]/12 text-[#F39C12]',
  completed: 'bg-[#E8445A]/12 text-[#E8445A]',
  warning: 'bg-[#E74C3C]/12 text-[#E74C3C]',
  info: 'bg-[#9B59B6]/12 text-[#9B59B6]',
};

export const StatusBadge: React.FC<StatusBadgeProps> = ({
  label,
  status,
  size = 'sm',
}) => {
  return (
    <span
      className={`inline-flex items-center rounded-full font-semibold tracking-[0.02em] ${STYLE_MAP[status]} ${
        size === 'sm' ? 'px-2.5 py-0.5 text-[10px]' : 'px-3 py-1 text-[11px]'
      }`}
    >
      {label}
    </span>
  );
};
