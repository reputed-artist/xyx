import React from 'react';
import { Heart, Home, MessageCircle, User } from 'lucide-react';
import { useApp } from '../context/AppContext';
import { AppRoute } from '../types';

interface NavItem {
  id: AppRoute;
  label: string;
  icon: React.ComponentType<{ className?: string; fill?: string }>;
}

const ITEMS: NavItem[] = [
  { id: 'home', label: 'Home', icon: Home },
  { id: 'connect', label: 'Connect', icon: Heart },
  { id: 'chat', label: 'Chat', icon: MessageCircle },
  { id: 'profile', label: 'Profile', icon: User },
];

export const AppNavigation: React.FC<{ active: AppRoute }> = ({ active }) => {
  const { navigate } = useApp();

  return (
    <>
      {/* Desktop / Tablet Left Navigation Rail */}
      <aside className="hidden md:flex fixed left-0 top-0 bottom-0 w-22 bg-white border-r border-[#F0F0F0] flex-col items-center py-6 z-30">
        <div className="w-10 h-10 rounded-xl bg-gradient-to-br from-[#E8445A] to-[#C0392B] flex items-center justify-center shadow-md shadow-[#E8445A]/25 mb-8">
          <Heart className="w-5 h-5 text-white" fill="currentColor" />
        </div>
        <nav className="flex flex-col gap-3 w-full px-2">
          {ITEMS.map((item) => {
            const Icon = item.icon;
            const isActive = active === item.id;
            return (
              <button
                key={item.id}
                onClick={() => navigate(item.id)}
                className={`flex flex-col items-center justify-center py-2.5 px-1 rounded-xl transition-all cursor-pointer ${
                  isActive
                    ? 'text-[#E8445A] bg-[#FFF5F6]'
                    : 'text-[#9E9E9E] hover:text-[#6B7280] hover:bg-[#FAFAFA]'
                }`}
              >
                <Icon
                  className="w-5 h-5"
                  fill={isActive && item.id === 'connect' ? 'currentColor' : 'none'}
                />
                <span
                  className={`mt-1 text-[11px] ${
                    isActive ? 'font-semibold' : 'font-normal'
                  }`}
                >
                  {item.label}
                </span>
              </button>
            );
          })}
        </nav>
      </aside>

      {/* Mobile Floating Pill Bottom Navigation */}
      <nav className="md:hidden fixed bottom-3 left-6 right-6 z-30">
        <div className="h-16 bg-white rounded-[32px] shadow-[0_8px_24px_rgba(0,0,0,0.12),0_4px_12px_rgba(232,68,90,0.08)] flex items-center justify-around px-2">
          {ITEMS.map((item) => {
            const Icon = item.icon;
            const isActive = active === item.id;
            return (
              <button
                key={item.id}
                onClick={() => navigate(item.id)}
                className="flex-1 flex flex-col items-center justify-center py-2 rounded-full transition-colors cursor-pointer"
              >
                <Icon
                  className={`w-[22px] h-[22px] transition-transform ${
                    isActive ? 'text-[#E8445A] scale-105' : 'text-[#BDBDBD]'
                  }`}
                  fill={isActive && item.id === 'connect' ? 'currentColor' : 'none'}
                />
                <span
                  className={`mt-0.5 text-[11px] ${
                    isActive
                      ? 'text-[#E8445A] font-semibold'
                      : 'text-[#BDBDBD] font-normal'
                  }`}
                >
                  {item.label}
                </span>
                <span
                  className={`mt-0.5 h-[3px] rounded-full bg-[#E8445A] transition-all duration-200 ${
                    isActive ? 'w-5 opacity-100' : 'w-0 opacity-0'
                  }`}
                />
              </button>
            );
          })}
        </div>
      </nav>
    </>
  );
};
