import React from 'react';
import {
  ArrowLeft,
  Cake,
  Camera,
  CheckCheck,
  Heart,
  MessageCircle,
  Sparkles,
  ThumbsUp,
} from 'lucide-react';
import { useApp } from '../context/AppContext';
import { NotificationItem } from '../types';

function NotifIcon({ type, color }: { type: NotificationItem['type']; color: string }) {
  const props = { className: 'w-5 h-5', style: { color } };
  switch (type) {
    case 'heart':
      return <Heart {...props} fill="currentColor" />;
    case 'moment':
      return <Camera {...props} />;
    case 'like':
      return <ThumbsUp {...props} />;
    case 'message':
      return <MessageCircle {...props} />;
    case 'anniversary':
      return <Cake {...props} />;
    default:
      return <Sparkles {...props} />;
  }
}

export const NotificationsScreen: React.FC = () => {
  const {
    notifications,
    markNotificationRead,
    markAllNotificationsRead,
    navigate,
  } = useApp();

  return (
    <div className="min-h-screen bg-[#FDF8F8] pb-24 md:pb-12 md:pl-22">
      <header className="sticky top-0 z-20 bg-[#E8445A] text-white shadow-sm">
        <div className="max-w-2xl mx-auto h-14 px-4 flex items-center justify-between">
          <div className="flex items-center gap-2">
            <button
              type="button"
              onClick={() => navigate('home')}
              className="w-9 h-9 rounded-full flex items-center justify-center hover:bg-white/15 cursor-pointer"
            >
              <ArrowLeft className="w-5 h-5" />
            </button>
            <h1 className="text-[18px] font-bold">Notifications</h1>
          </div>

          <button
            type="button"
            onClick={markAllNotificationsRead}
            className="flex items-center gap-1 text-[12px] font-semibold bg-white/15 hover:bg-white/25 px-3 py-1.5 rounded-full cursor-pointer"
          >
            <CheckCheck className="w-4 h-4" />
            <span>Mark all read</span>
          </button>
        </div>
      </header>

      <main className="max-w-2xl mx-auto px-3 py-3 space-y-2.5">
        {notifications.map((notif) => (
          <button
            key={notif.id}
            type="button"
            onClick={() => markNotificationRead(notif.id)}
            className="w-full text-left bg-white rounded-2xl px-4 py-3.5 shadow-[0_2px_8px_rgba(0,0,0,0.04)] flex items-center gap-3.5 hover:bg-[#FAFAFA] transition-colors cursor-pointer"
          >
            <div
              className="w-12 h-12 rounded-full flex items-center justify-center shrink-0"
              style={{ backgroundColor: `${notif.color}25` }}
            >
              <NotifIcon type={notif.type} color={notif.color} />
            </div>

            <div className="flex-1 min-w-0">
              <p className="text-[14px] font-semibold text-[#1A1A2E]">{notif.title}</p>
              <p className="text-[12px] text-[#9E9E9E] mt-0.5">{notif.subtitle}</p>
            </div>

            {notif.unread && (
              <span className="w-2.5 h-2.5 rounded-full bg-[#E8445A] shrink-0" />
            )}
          </button>
        ))}
      </main>
    </div>
  );
};
