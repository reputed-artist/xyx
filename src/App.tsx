import React from 'react';
import { AppProvider, useApp } from './context/AppContext';
import { AppNavigation } from './components/AppNavigation';
import { AuthScreen } from './screens/AuthScreen';
import { HomeScreen } from './screens/HomeScreen';
import { TodaysPlansScreen } from './screens/TodaysPlansScreen';
import { ChatScreen } from './screens/ChatScreen';
import { PartnerConnectionScreen } from './screens/PartnerConnectionScreen';
import { NotificationsScreen } from './screens/NotificationsScreen';
import { ProfileScreen } from './screens/ProfileScreen';
import { CoupleLevelScreen } from './screens/CoupleLevelScreen';
import { PinLockScreen } from './components/PinLockScreen';

const ToastOverlay: React.FC = () => {
  const { toast } = useApp();
  if (!toast) return null;

  const bgMap = {
    primary: 'bg-[#E8445A]',
    success: 'bg-[#27AE60]',
    warning: 'bg-[#F39C12]',
    error: 'bg-[#E74C3C]',
    muted: 'bg-[#1A1A2E]',
    info: 'bg-[#2980B9]',
  };

  return (
    <div className="fixed top-16 left-1/2 -translate-x-1/2 z-[60] px-4 w-full max-w-md pointer-events-none">
      <div
        className={`${
          bgMap[toast.tone ?? 'primary']
        } text-white px-4 py-3 rounded-xl shadow-lg text-[13px] font-semibold text-center`}
      >
        {toast.text}
      </div>
    </div>
  );
};

const AppRouter: React.FC = () => {
  const { isAuthenticated, route, isAppLocked } = useApp();

  if (isAppLocked) {
    return <PinLockScreen />;
  }

  if (!isAuthenticated || route === 'auth') {
    return <AuthScreen />;
  }

  const showNav =
    route === 'home' ||
    route === 'connect' ||
    route === 'profile';

  return (
    <>
      {route === 'home' && <HomeScreen />}
      {route === 'connect' && <PartnerConnectionScreen />}
      {route === 'chat' && <ChatScreen />}
      {route === 'profile' && <ProfileScreen />}
      {route === 'coupleLevel' && <CoupleLevelScreen />}
      {route === 'plans' && <TodaysPlansScreen />}
      {route === 'notifications' && <NotificationsScreen />}
      {showNav && <AppNavigation active={route} />}
    </>
  );
};

export function App() {
  return (
    <AppProvider>
      <AppRouter />
      <ToastOverlay />
    </AppProvider>
  );
}

export default App;
