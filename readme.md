Lockt/
├── Lockt.xcodeproj/
└── Lockt/
├── LocktApp.swift ← @main entry, scenePhase lifecycle handling
├── Info.plist
├── Lockt.entitlements
├── Assets.xcassets/ ← App icon (olive lock design)
│
├── Models/
│ ├── AppSession.swift ← Earn session (start/end, earned minutes)
│ ├── TrackedApp.swift ← Earn/fun app model (name, icon, minutes)
│ └── UsageSnapshot.swift ← Screen time usage data point
│
├── Managers/
│ ├── SessionManager.swift ← Timer, earn tracking, @Published dailyGoalMinutes
│ ├── PersistenceManager.swift← UserDefaults storage for all app data
│ ├── ScreenTimeManager.swift ← FamilyControls auth, usage report stub
│ ├── AppListManager.swift ← Earn/fun app lists, add/remove, lock logic
│ └── StreakManager.swift ← Streak tracking, bonus tiers (3/7/14/30 day)
│
├── Views/
│ ├── ContentView.swift ← 4-tab root (Home, Earn, Apps, Profile)
│ ├── HomeView.swift ← Balance card, daily goal, earn/fun app rows
│ ├── EarnView.swift ← Daily goal picker, streak bonuses, stats
│ ├── AppsView.swift ← Add/remove earn & fun apps, lock when balance > 0
│ ├── SettingsView.swift ← ProfileView (avatar, name, lifetime stats)
│ ├── AppSettingsView.swift ← Gear icon settings (theme, legal, privacy, help)
│ ├── StatsView.swift ← (Legacy stats view)
│ ├── TimerView.swift ← (Legacy timer view)
│ └── Components/
│ ├── BalanceCard.swift ← Olive card with balance, streak badge, progress
│ ├── DailyGoalCard.swift ← Goal progress with bonus info
│ └── AppRow.swift ← Reusable row with icon, name, action button
│
└── Extensions/
├── Theme.swift ← Earthy color palette (olive, khaki, warm tones)
└── Date+Extensions.swift ← Date formatting helpers
