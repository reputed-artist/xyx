import {
  ChallengeItem,
  ChallengeSuggestion,
  ChatMessage,
  LifeGoalItem,
  Moment,
  NotificationItem,
  PendingPartnerRequest,
  PlanItem,
  SuggestedProfileActivity,
  UserProfile,
} from '../types';

export const DEMO_USER_PROFILE: UserProfile = {
  id: 'user-arjun-001',
  email: 'arjun@couplemadness.app',
  phone: '+1 555 234 5678',
  dob: '1998-08-14',
  username: 'arjun_sharma',
  displayName: 'Arjun Sharma',
  gender: 'male',
  avatarUrl:
    'https://images.pexels.com/photos/1681010/pexels-photo-1681010.jpeg?auto=compress&cs=tinysrgb&w=400',
  backgroundPictureUrl:
    'https://images.pexels.com/photos/931177/pexels-photo-931177.jpeg?auto=compress&cs=tinysrgb&w=1000',
  statusLine: '💕 Living our love story',
  bio: 'Living our love story one moment at a time 💕',
};

export const PARTNER_INFO = {
  id: 'partner-priya-001',
  name: 'Priya Nair',
  connectionCardName: 'Sophia Chen',
  handle: '@priya_nair',
  phone: '+1 (555) 381-9204',
  avatarUrl:
    'https://images.unsplash.com/photo-1669199818951-027e0ce04ef8?auto=format&fit=crop&w=400&q=80',
  connectedSince: 'March 3, 2025',
  daysTogether: 247,
  totalHeartPings: 1842,
  activitiesCompleted: 38,
  heartsSentToday: 3,
  lastActive: '2 min ago',
};

export const INITIAL_MOMENTS: Moment[] = [
  {
    id: 'm-1',
    userId: 'partner-priya-001',
    authorName: 'Partner',
    authorAvatarUrl: PARTNER_INFO.avatarUrl,
    text: 'Found this cozy little corner café during our afternoon walk. Your oat latte order is officially memorized!',
    imageUrl:
      'https://images.pexels.com/photos/302899/pexels-photo-302899.jpeg?auto=compress&cs=tinysrgb&w=900',
    heartCount: 14,
    createdAt: new Date(Date.now() - 1000 * 60 * 42).toISOString(),
    isLiked: true,
    linkedType: 'plan',
    linkedId: 'plan-1',
    linkedTitle: 'Morning walk together',
    proofStatus: 'verified',
    proofSubmittedBy: 'female',
    proofTimestamp: 'Today, 7:45 AM',
    proofLocation: 'Oakwood Park Café',
    comments: [
      {
        id: 'mc-1',
        authorRole: 'male',
        authorName: 'Arjun',
        authorAvatarUrl: DEMO_USER_PROFILE.avatarUrl,
        text: 'Best oat latte spot in town! Let’s go again this Saturday morning ☕❤️',
        createdAt: new Date(Date.now() - 1000 * 60 * 30).toISOString(),
        likeCount: 1,
        likedByRoles: ['female'],
        replies: [
          {
            id: 'mc-1-r1',
            authorRole: 'female',
            authorName: 'Priya',
            authorAvatarUrl: PARTNER_INFO.avatarUrl,
            text: 'Deal! My treat for croissants next time 😋',
            createdAt: new Date(Date.now() - 1000 * 60 * 18).toISOString(),
            likeCount: 1,
            likedByRoles: ['male'],
          },
        ],
      },
    ],
  },
  {
    id: 'm-2',
    userId: 'user-arjun-001',
    authorName: 'You',
    authorAvatarUrl: DEMO_USER_PROFILE.avatarUrl,
    text: 'Golden hour hit different on our sunset picnic at the hill overlook. Still thinking about those homemade brownies.',
    imageUrl:
      'https://images.pexels.com/photos/1024993/pexels-photo-1024993.jpeg?auto=compress&cs=tinysrgb&w=900',
    heartCount: 27,
    createdAt: new Date(Date.now() - 1000 * 60 * 60 * 5).toISOString(),
    isLiked: false,
    comments: [
      {
        id: 'mc-2',
        authorRole: 'female',
        authorName: 'Priya',
        authorAvatarUrl: PARTNER_INFO.avatarUrl,
        text: 'That sunset view was unreal 🌅',
        createdAt: new Date(Date.now() - 1000 * 60 * 60 * 4).toISOString(),
        likeCount: 1,
        likedByRoles: ['male'],
        replies: [],
      },
    ],
  },
  {
    id: 'm-3',
    userId: 'partner-priya-001',
    authorName: 'Partner',
    authorAvatarUrl: PARTNER_INFO.avatarUrl,
    text: 'Late-night pasta experiment turned out 10/10. Next time we make double garlic bread!',
    imageUrl:
      'https://images.pexels.com/photos/1279330/pexels-photo-1279330.jpeg?auto=compress&cs=tinysrgb&w=900',
    heartCount: 19,
    createdAt: new Date(Date.now() - 1000 * 60 * 60 * 26).toISOString(),
    isLiked: false,
  },
  {
    id: 'm-4',
    userId: 'partner-priya-001',
    authorName: 'Partner',
    authorAvatarUrl: PARTNER_INFO.avatarUrl,
    text: 'Baked warm cinnamon swirl cookies completely from scratch — challenge crushed!',
    imageUrl:
      'https://images.pexels.com/photos/230325/pexels-photo-230325.jpeg?auto=compress&cs=tinysrgb&w=900',
    heartCount: 22,
    createdAt: new Date(Date.now() - 1000 * 60 * 60 * 40).toISOString(),
    isLiked: true,
    linkedType: 'challenge',
    linkedId: 'ch-3',
    linkedTitle: 'Bake Something From Scratch',
    proofStatus: 'verified',
    proofSubmittedBy: 'female',
    proofTimestamp: 'Sat, 4:15 PM',
    proofLocation: 'Home Kitchen',
  },
];

export const INITIAL_PLANS: PlanItem[] = [
  {
    id: 'plan-1',
    title: 'Morning walk together',
    time: 'Today, 7:00 AM',
    description: 'Start the day with a refreshing walk and some quality time.',
    details:
      'Choose a nearby park or a quiet neighbourhood route that feels relaxing for both of you.',
    iconName: 'walk',
    color: '#27AE60',
    status: 'completed',
    statusLabel: 'Verified',
    isRequest: false,
    requestStatus: 'accepted',
    requestedBy: 'female',
    requestedTo: 'male',
    proofStatus: 'verified',
    proofMomentId: 'm-1',
  },
  {
    id: 'plan-2',
    title: 'Cook dinner — pasta night',
    time: 'Today, 7:30 PM',
    description:
      "Homemade pasta with your favorite sauce. Don't forget the garlic bread!",
    details:
      'Pick a simple recipe, play music while you cook, and use this as a cozy shared activity.',
    iconName: 'dinner',
    color: '#F39C12',
    status: 'pending',
    statusLabel: 'Planned',
    isRequest: false,
    proofStatus: 'none',
  },
  {
    id: 'plan-3',
    title: 'Movie: Interstellar rewatch',
    time: 'Tonight, 9:00 PM',
    description:
      'Cozy up on the couch and experience the cosmos together again.',
    details:
      'Create a little movie snack board with popcorn and drinks before the film starts.',
    iconName: 'movie',
    color: '#9B59B6',
    status: 'pending',
    statusLabel: 'Planned',
    isRequest: false,
    proofStatus: 'none',
  },
  {
    id: 'plan-4',
    title: 'Weekend hike — Blue Ridge',
    time: 'Sat, Apr 15',
    description: 'Pack your bags! A scenic hike with breathtaking views awaits.',
    details:
      'Check the weather ahead of time and bring a picnic to make the hike feel extra special.',
    iconName: 'hike',
    color: '#2980B9',
    status: 'info',
    statusLabel: 'This week',
    isRequest: false,
    proofStatus: 'none',
  },
  {
    id: 'plan-req-1',
    title: 'Sunset kayaking at Lake View',
    time: 'Sun, 5:30 PM',
    description: 'Rent a tandem kayak and catch the sunset reflection on the water.',
    details: 'Requested by Priya for Arjun to confirm.',
    iconName: 'sun',
    color: '#E8445A',
    status: 'pending',
    statusLabel: 'Requested',
    isRequest: true,
    requestStatus: 'pending',
    requestedBy: 'female',
    requestedTo: 'male',
    proofStatus: 'none',
  },
  {
    id: 'plan-req-2',
    title: 'Midnight street taco run',
    time: 'Fri, 10:30 PM',
    description: 'Drive downtown for tacos and mango agua fresca after work.',
    details: 'Requested by Arjun for Priya to confirm.',
    iconName: 'dinner',
    color: '#9B59B6',
    status: 'pending',
    statusLabel: 'Requested',
    isRequest: true,
    requestStatus: 'pending',
    requestedBy: 'male',
    requestedTo: 'female',
    proofStatus: 'none',
  },
];

export const INITIAL_CHALLENGES: ChallengeItem[] = [
  {
    id: 'ch-1',
    title: 'No-Phone Cozy Dinner',
    description:
      'Both partners put phones in another room for 2 full hours while cooking and eating together.',
    scheduledTime: 'Tonight, 8:00 PM',
    rewardOrStake: 'Winner picks weekend brunch spot',
    createdBy: 'female',
    targetPartner: 'male',
    status: 'pending',
    proofStatus: 'none',
    color: '#E8445A',
  },
  {
    id: 'ch-2',
    title: '10k Steps Sunset Walk',
    description:
      'Complete 10,000 steps together before dusk and snap a selfie at the halfway mark.',
    scheduledTime: 'Tomorrow, 5:00 PM',
    rewardOrStake: 'Loser gives a 20-min shoulder massage',
    createdBy: 'male',
    targetPartner: 'female',
    status: 'accepted',
    proofStatus: 'none',
    color: '#9B59B6',
  },
  {
    id: 'ch-3',
    title: 'Bake Something From Scratch',
    description: 'Surprise each other by baking a dessert without using a box mix.',
    scheduledTime: 'Sat, 3:00 PM',
    rewardOrStake: 'Breakfast in bed on Sunday',
    createdBy: 'male',
    targetPartner: 'female',
    status: 'completed',
    proofStatus: 'verified',
    proofMomentId: 'm-4',
    color: '#27AE60',
  },
];

export const INITIAL_LIFE_GOALS: LifeGoalItem[] = [
  {
    id: 'goal-1',
    title: 'Watch Cherry Blossoms in Kyoto',
    category: 'Travel',
    targetDate: 'Spring 2027',
    description:
      'Plan a two-week Japan trip together during cherry blossom season and walk the Philosopher’s Path.',
    createdBy: 'male',
    visibility: 'open',
    status: 'active',
    proofStatus: 'none',
    color: '#E8445A',
  },
  {
    id: 'goal-2',
    title: 'Cook 20 New World Cuisines',
    category: 'Adventure',
    targetDate: 'Dec 2026',
    description:
      'Try cooking a dish from 20 different countries at home and capture every meal in Moments.',
    createdBy: 'female',
    visibility: 'open',
    status: 'active',
    proofStatus: 'none',
    color: '#F39C12',
  },
  {
    id: 'goal-3',
    title: 'Build Our Emergency & Travel Fund',
    category: 'Finance',
    targetDate: 'Aug 2026',
    description:
      'Save consistently together every month toward future adventures and a cozy home.',
    createdBy: 'male',
    visibility: 'open',
    status: 'achieved',
    proofStatus: 'verified',
    color: '#27AE60',
  },
];

export const INITIAL_CHALLENGE_SUGGESTIONS: ChallengeSuggestion[] = [
  {
    id: 'cs-1',
    title: 'Ice Bath Challenge',
    summary:
      'Brave a 2-minute ice-cold bath together and capture your post-plunge reaction!',
    details:
      'Fill a tub or plunge bin with cold water and ice bags, set a 2-minute timer, hold hands or coach each other through steady breathing, and post a freezing victory selfie as proof.',
    rewardOrStake: 'Winner picks cozy hot cocoa & dinner',
    category: 'Wellness',
    color: '#2980B9',
  },
  {
    id: 'cs-2',
    title: 'Mud Bath Spa Challenge',
    summary:
      'Do a messy mineral mud bath or full-body clay mask session together and snap a muddy photo!',
    details:
      'Grab natural spa clay or book a couples mud bath, apply generously without skipping faces, wait 15 minutes with relaxing music, and take a funny before/after proof photo.',
    rewardOrStake: 'Loser gives a 20-min shoulder massage',
    category: 'Fun & Spa',
    color: '#8E44AD',
  },
  {
    id: 'cs-3',
    title: '24-Hour Yes Day Challenge',
    summary:
      'Say "Yes" to every fun mini-request your partner makes for one full day.',
    details:
      'Agree on a friendly budget beforehand, then take turns picking spontaneous snacks, playlists, coffee stops, and mini-adventures all day without saying no!',
    rewardOrStake: 'Loser plans next weekend date',
    category: 'Playful',
    color: '#E8445A',
  },
  {
    id: 'cs-4',
    title: 'Blindfolded Taste Test',
    summary:
      'Guess 5 mystery bites or drinks prepared by your partner while blindfolded.',
    details:
      'Prep 5 sweet, tangy, or savory bites in secret. One partner wears a blindfold and guesses each flavor—highest score wins!',
    rewardOrStake: 'Loser cooks Sunday breakfast',
    category: 'Food',
    color: '#F39C12',
  },
  {
    id: 'cs-5',
    title: 'Sunrise Cold Plunge & Run',
    summary:
      'Wake up at 6 AM for a 3 km morning jog followed by a refreshing cold shower.',
    details:
      'Zero snoozing allowed! Lace up right at sunrise, run or briskly walk 3 km side-by-side, and finish with a 60-second cold plunge.',
    rewardOrStake: 'Loser buys artisan coffee & pastries',
    category: 'Fitness',
    color: '#27AE60',
  },
  {
    id: 'cs-6',
    title: 'Silent Eye-Contact Dinner',
    summary:
      'Share a candlelit dinner for 30 minutes communicating only through expressions & gestures.',
    details:
      'No speaking and no phones on the table for 30 minutes. First person to talk or burst out laughing loses the round!',
    rewardOrStake: 'Winner picks tonight’s movie',
    category: 'Romantic',
    color: '#C0392B',
  },
  {
    id: 'cs-7',
    title: 'Coin-Flip Mystery Drive',
    summary:
      'Flip a coin at 5 intersections and explore wherever chance takes you both.',
    details:
      'Queue your favorite road trip playlist, flip a coin at five consecutive turns (heads = left, tails = right), and grab dessert at the closest spot you discover.',
    rewardOrStake: 'Treat each other at the surprise stop',
    category: 'Adventure',
    color: '#16A085',
  },
  {
    id: 'cs-8',
    title: '20-Min Partner Portrait Paint',
    summary:
      'Paint each other’s portrait in 20 minutes without peeking until the big reveal!',
    details:
      'Sit across from each other with mini canvases and acrylic paints. Keep your artwork hidden until the timer hits zero, then reveal simultaneously.',
    rewardOrStake: 'Loser frames both portraits',
    category: 'Creative',
    color: '#9B59B6',
  },
];

export const INITIAL_SUGGESTIONS: PlanItem[] = [
  {
    id: 'sug-1',
    title: 'Sunrise coffee date',
    time: 'Suggested',
    description: 'Wake up early and enjoy coffee while watching the sunrise together.',
    details:
      'Pack your favorite thermos, bring a cozy blanket, and pick a lookout spot nearby.',
    iconName: 'sun',
    color: '#F1C40F',
    status: 'info',
    statusLabel: 'Suggested',
  },
  {
    id: 'sug-2',
    title: 'Paint together',
    time: 'Suggested',
    description: 'Create art side by side and compare your favorite parts afterwards.',
    details:
      'Choose a simple canvas or paper, pick a color palette, and enjoy a relaxed creative hour.',
    iconName: 'brush',
    color: '#8E44AD',
    status: 'info',
    statusLabel: 'Suggested',
  },
  {
    id: 'sug-3',
    title: 'Memory lane walk',
    time: 'Suggested',
    description: 'Walk through the places that mean something to your relationship.',
    details:
      'Share a favorite story at each stop and take a few photos to capture the moment.',
    iconName: 'landscape',
    color: '#2980B9',
    status: 'info',
    statusLabel: 'Suggested',
  },
  {
    id: 'sug-4',
    title: 'Puzzle night',
    time: 'Suggested',
    description: 'Work on a puzzle together with snacks and good music.',
    details:
      'Pick a puzzle that fits your mood and spend the evening chatting while you build it.',
    iconName: 'puzzle',
    color: '#2ECC71',
    status: 'info',
    statusLabel: 'Suggested',
  },
  {
    id: 'sug-5',
    title: 'Stargazing picnic',
    time: 'Suggested',
    description: 'Spread a blanket under the night sky with warm drinks and stargazing apps.',
    details:
      'Find a spot away from bright streetlights, bring cozy hoodies, and spot constellations together.',
    iconName: 'stars',
    color: '#6C5CE7',
    status: 'info',
    statusLabel: 'Suggested',
  },
  {
    id: 'sug-6',
    title: 'Farmers market brunch',
    time: 'Suggested',
    description: 'Stroll through local stalls, sample fresh pastries, and pick ingredients for lunch.',
    details:
      'Split a cinnamon roll and iced coffee while picking fresh flowers and seasonal fruit.',
    iconName: 'coffee',
    color: '#E67E22',
    status: 'info',
    statusLabel: 'Suggested',
  },
  {
    id: 'sug-7',
    title: 'Sunset bike ride',
    time: 'Suggested',
    description: 'Ride along a scenic trail together and pause for ice cream along the way.',
    details:
      'Choose an easy lakeside or park route during golden hour and snap a photo at the turnaround.',
    iconName: 'walk',
    color: '#16A085',
    status: 'info',
    statusLabel: 'Suggested',
  },
  {
    id: 'sug-8',
    title: 'Homemade taco & mocktail bar',
    time: 'Suggested',
    description: 'Set up a fun DIY taco spread and invent signature mocktails for each other.',
    details:
      'Rate each other’s custom mocktail creation out of 10 while cooking your favorite fillings.',
    iconName: 'dinner',
    color: '#E8445A',
    status: 'info',
    statusLabel: 'Suggested',
  },
  {
    id: 'sug-9',
    title: 'Drive-in or projector movie night',
    time: 'Suggested',
    description: 'Turn your living room or car trunk into a cozy mini cinema with blankets.',
    details:
      'Stack extra pillows, pop buttered popcorn, and queue up a comfort classic you both love.',
    iconName: 'movie',
    color: '#9B59B6',
    status: 'info',
    statusLabel: 'Suggested',
  },
  {
    id: 'sug-10',
    title: 'Botanical garden photo walk',
    time: 'Suggested',
    description: 'Explore greenhouses and garden trails while taking candid portraits of each other.',
    details:
      'Challenge yourselves to capture your favorite 5 moments to upload straight to your timeline.',
    iconName: 'hike',
    color: '#27AE60',
    status: 'info',
    statusLabel: 'Suggested',
  },
];

export const INITIAL_CHAT_MESSAGES: ChatMessage[] = [
  {
    id: 'msg-1',
    sender: 'partner',
    text: 'Hey! How was your day? 😊',
    timestamp: '10:30 AM',
    sentAt: new Date(2025, 11, 13, 10, 30).toISOString(),
  },
  {
    id: 'msg-2',
    sender: 'you',
    text: 'It was great! Just finished the project.',
    timestamp: '10:35 AM',
    sentAt: new Date(2025, 11, 13, 10, 35).toISOString(),
    status: 'read',
  },
  {
    id: 'msg-3',
    sender: 'partner',
    text: "That's amazing! Congratulations! 🎉",
    timestamp: '10:36 AM',
    sentAt: new Date(2025, 11, 13, 10, 36).toISOString(),
  },
  {
    id: 'msg-4',
    sender: 'partner',
    text: "Let's celebrate tonight with dinner?",
    timestamp: '10:37 AM',
    sentAt: new Date(2025, 11, 13, 10, 37).toISOString(),
  },
  {
    id: 'msg-5',
    sender: 'you',
    text: "Absolutely! Let's go to that new restaurant downtown.",
    timestamp: '10:40 AM',
    sentAt: new Date(2025, 11, 13, 10, 40).toISOString(),
    status: 'read',
  },
];

export const INITIAL_NOTIFICATIONS: NotificationItem[] = [
  {
    id: 'n-1',
    title: 'Priya sent you a heart ping',
    subtitle: 'Just now',
    type: 'heart',
    color: '#E91E63',
    unread: true,
  },
  {
    id: 'n-2',
    title: 'New moment from Priya',
    subtitle: '2 minutes ago',
    type: 'moment',
    color: '#9B59B6',
    unread: true,
  },
  {
    id: 'n-3',
    title: 'Priya liked your moment',
    subtitle: '15 minutes ago',
    type: 'like',
    color: '#E8445A',
    unread: false,
  },
  {
    id: 'n-4',
    title: 'Activity: Movie Night completed',
    subtitle: '1 hour ago',
    type: 'activity',
    color: '#F39C12',
    unread: false,
  },
  {
    id: 'n-5',
    title: 'Priya sent you a message',
    subtitle: '2 hours ago',
    type: 'message',
    color: '#2980B9',
    unread: false,
  },
  {
    id: 'n-6',
    title: 'New moment from Priya',
    subtitle: '3 hours ago',
    type: 'moment',
    color: '#9B59B6',
    unread: false,
  },
  {
    id: 'n-7',
    title: 'Priya sent you a heart ping',
    subtitle: 'Yesterday',
    type: 'heart',
    color: '#E91E63',
    unread: false,
  },
  {
    id: 'n-8',
    title: 'Connection anniversary: 247 days',
    subtitle: '2 days ago',
    type: 'anniversary',
    color: '#8E44AD',
    unread: false,
  },
];

export const INITIAL_PENDING_REQUESTS: PendingPartnerRequest[] = [
  {
    id: 'req_001',
    name: 'Sophia Chen',
    phone: '+1 (555) 381-9204',
    imageUrl:
      'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=400&q=80',
    sentTime: '5 min ago',
    message: 'Hey love! Accept my request 💕',
  },
  {
    id: 'req_002',
    name: 'Aisha Okonkwo',
    phone: '+1 (555) 729-3341',
    imageUrl:
      'https://images.unsplash.com/photo-1531123897727-8f129e1688ce?auto=format&fit=crop&w=400&q=80',
    sentTime: '2 hrs ago',
    message: '',
  },
];

export const INITIAL_PROFILE_SUGGESTIONS: SuggestedProfileActivity[] = [
  {
    id: 'ps-1',
    title: 'Sunrise yoga together',
    description: 'Start the day with a 20-min yoga flow — great for both of you.',
    iconName: 'yoga',
    color: '#F39C12',
    duration: '20 min',
    badgeStatus: 'pending',
    badgeLabel: 'Wellness',
    isAdded: false,
  },
  {
    id: 'ps-2',
    title: 'Cook a new recipe',
    description:
      'Pick a dish neither of you has tried before. Make it an adventure.',
    iconName: 'cook',
    color: '#E8445A',
    duration: '1 hr',
    badgeStatus: 'info',
    badgeLabel: 'Food',
    isAdded: false,
  },
  {
    id: 'ps-3',
    title: 'Evening stargazing',
    description: 'Find a quiet spot away from city lights. Bring blankets.',
    iconName: 'star',
    color: '#9B59B6',
    duration: '1.5 hr',
    badgeStatus: 'active',
    badgeLabel: 'Outdoors',
    isAdded: false,
  },
  {
    id: 'ps-4',
    title: 'Write letters to each other',
    description:
      'Old-fashioned but heartfelt — write what you love about each other.',
    iconName: 'mail',
    color: '#2980B9',
    duration: '30 min',
    badgeStatus: 'completed',
    badgeLabel: 'Romantic',
    isAdded: false,
  },
];
