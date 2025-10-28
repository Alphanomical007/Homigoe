# Visual Subcategory Page - Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│                    VisualSubcategoryPage                            │
│                      (StatefulWidget)                               │
└─────────────────────────────────────────────────────────────────────┘
                                │
                                │ CustomScrollView
                                ▼
    ┌───────────────────────────────────────────────────────┐
    │                  SliverAppBar                         │
    │  ┌─────────────────────────────────────────────┐     │
    │  │      Hero Image with Gradient Overlay       │     │
    │  │      (Main Category Image + Title)          │     │
    │  │         expandedHeight: 200px               │     │
    │  └─────────────────────────────────────────────┘     │
    └───────────────────────────────────────────────────────┘
                                │
                                ▼
    ┌───────────────────────────────────────────────────────┐
    │        SliverPersistentHeader (STICKY)                │
    │  ╔═══════════════════════════════════════════════╗   │
    │  ║  _SubcategoryNavigatorDelegate                ║   │
    │  ║  ┌─────┐ ┌─────┐ ┌─────┐ ┌─────┐ ┌─────┐   ║   │
    │  ║  │ IMG │ │ IMG │ │ IMG │ │ IMG │ │ IMG │ → ║   │
    │  ║  │ Plum│ │Elec │ │Carp │ │Paint│ │ AC  │   ║   │
    │  ║  └─────┘ └─────┘ └─────┘ └─────┘ └─────┘   ║   │
    │  ║  120x76  Selected   Text    Shimmer  Check  ║   │
    │  ║          Border    Overlay  Loading  Icon   ║   │
    │  ╚═══════════════════════════════════════════════╝   │
    │         height: 100px, horizontal scroll              │
    └───────────────────────────────────────────────────────┘
                                │
                                ▼
    ┌───────────────────────────────────────────────────────┐
    │           SliverToBoxAdapter                          │
    │  ┌─────────────────────────────────────────────┐     │
    │  │      BreadcrumbNavigation                   │     │
    │  │      Home > Category Name                   │     │
    │  └─────────────────────────────────────────────┘     │
    └───────────────────────────────────────────────────────┘
                                │
                                ▼
    ┌───────────────────────────────────────────────────────┐
    │                  SliverList                           │
    │                                                       │
    │  ╔═══════════════════════════════════════════════╗   │
    │  ║  _SubcategorySection (key[0])                 ║   │
    │  ║  ┌─────────────────────────────────────────┐ ║   │
    │  ║  │ ┃ Plumbing (Header)                      │ ║   │
    │  ║  │   Description of subcategory             │ ║   │
    │  ║  └─────────────────────────────────────────┘ ║   │
    │  ║  ┌─────────────────────────────────────────┐ ║   │
    │  ║  │ _EnhancedServiceCard (FadeIn + SlideUp) │ ║   │
    │  ║  │ ┌───┐ Service Name           [ADD]      │ ║   │
    │  ║  │ │IMG│ ₹500 • 30 mins                    │ ║   │
    │  ║  │ └───┘ Short description...              │ ║   │
    │  ║  └─────────────────────────────────────────┘ ║   │
    │  ║  ┌─────────────────────────────────────────┐ ║   │
    │  ║  │ _EnhancedServiceCard                    │ ║   │
    │  ║  │ [Another service...]                    │ ║   │
    │  ║  └─────────────────────────────────────────┘ ║   │
    │  ╚═══════════════════════════════════════════════╝   │
    │                                                       │
    │  ╔═══════════════════════════════════════════════╗   │
    │  ║  _SubcategorySection (key[1])                 ║   │
    │  ║  ┌─────────────────────────────────────────┐ ║   │
    │  ║  │ ┃ Electrical (Header)                    │ ║   │
    │  ║  │   Description...                         │ ║   │
    │  ║  └─────────────────────────────────────────┘ ║   │
    │  ║  [Services...]                                ║   │
    │  ╚═══════════════════════════════════════════════╝   │
    │                                                       │
    │  [More subcategory sections...]                      │
    └───────────────────────────────────────────────────────┘

═══════════════════════════════════════════════════════════════════════
                    DATA FLOW & INTERACTIONS
═══════════════════════════════════════════════════════════════════════

┌─────────────────────────────────────────────────────────────────────┐
│                     TWO-WAY SYNCHRONIZATION                         │
└─────────────────────────────────────────────────────────────────────┘

USER TAPS SUBCATEGORY CARD:
┌──────────┐   onTap    ┌─────────────────┐   setState   ┌──────────┐
│ Navigator│ ─────────> │_onSubcategoryTap│ ──────────> │ Update   │
│   Card   │            │    ped(index)   │              │ selected │
└──────────┘            └─────────────────┘              │  Index   │
                                │                        └──────────┘
                                │ animateTo()                  │
                                ▼                              │
                        ┌──────────────┐                       │
                        │ Scroll to    │ <─────────────────────┘
                        │ Service      │   _isProgrammaticScroll = true
                        │ Section      │   (300ms animation)
                        └──────────────┘
                                │
                                ▼
                        (Scroll completes)
                        _isProgrammaticScroll = false


USER SCROLLS SERVICE LIST:
┌──────────┐  onScroll  ┌──────────────┐  debounce  ┌─────────────────┐
│ Service  │ ────────> │ _onScroll()  │ ────────> │_updateSelected  │
│   List   │           └──────────────┘  (100ms)  │SubcategoryFrom  │
└──────────┘                                       │   Scroll()      │
                                                   └─────────────────┘
                                                           │
                    ┌──────────────────────────────────────┘
                    │ Calculate visible section using GlobalKeys
                    ▼
            ┌──────────────────┐
            │ RenderBox.       │
            │ localToGlobal()  │
            └──────────────────┘
                    │
                    │ Section in viewport?
                    ▼
            ┌──────────────────┐
            │ setState() to    │
            │ update selected  │
            │ index            │
            └──────────────────┘
                    │
                    ▼
            ┌──────────────────┐
            │ _scrollNavTo     │
            │ Index() to center│
            │ card in navigator│
            └──────────────────┘

═══════════════════════════════════════════════════════════════════════
                         COMPONENT TREE
═══════════════════════════════════════════════════════════════════════

VisualSubcategoryPage (StatefulWidget)
│
├── State Variables:
│   ├── _scrollController (ScrollController)
│   ├── _navScrollController (ScrollController)
│   ├── _selectedSubcategoryIndex (int)
│   ├── _isProgrammaticScroll (bool)
│   ├── _scrollDebounceTimer (Timer?)
│   └── _itemKeys (Map<int, GlobalKey>)
│
├── CustomScrollView
│   ├── SliverAppBar (Hero Image)
│   ├── SliverPersistentHeader
│   │   └── _SubcategoryNavigatorDelegate
│   │       └── ListView.builder (horizontal)
│   │           └── _VisualSubcategoryCard (×N)
│   │               └── State (_VisualSubcategoryCardState)
│   │                   ├── _scaleController
│   │                   ├── _imageLoaded (bool)
│   │                   └── AnimatedScale
│   │                       └── AnimatedContainer
│   │                           ├── Image.network (with shimmer)
│   │                           ├── Gradient scrim
│   │                           ├── Text overlay
│   │                           └── Check icon (if selected)
│   │
│   ├── SliverToBoxAdapter (Breadcrumb)
│   │
│   └── SliverList
│       └── _SubcategorySection (×N subcategories)
│           ├── Section Header (name + description)
│           └── List of _EnhancedServiceCard
│               └── State (_EnhancedServiceCardState)
│                   ├── _fadeController
│                   ├── _fadeAnimation
│                   └── FadeTransition + SlideTransition
│                       ├── Service thumbnail
│                       ├── Service details (name, price, duration)
│                       └── ADD button

═══════════════════════════════════════════════════════════════════════
                       ANIMATION TIMELINE
═══════════════════════════════════════════════════════════════════════

SUBCATEGORY CARD SELECTION:
┌────────────────────────────────────────────────────────────────────┐
│ 0ms    │ 50ms   │ 100ms  │ 150ms  │ 200ms                         │
│ ────────────────────────────────────────────────────               │
│ Tap    │ Scale  │        │        │ Complete                       │
│        │ 0.95→1 │ Border │ Check  │ + Shadow                       │
│        │        │ appears│ icon   │                                │
└────────────────────────────────────────────────────────────────────┘
                Duration: 200ms, Curve: easeInOut

SERVICE CARD APPEARANCE:
┌────────────────────────────────────────────────────────────────────┐
│ 0ms    │ 100ms  │ 200ms  │ 300ms  │ 400ms                         │
│ ────────────────────────────────────────────────────────           │
│ Render │ Fade   │ Fade   │ Slide  │ Complete                       │
│ start  │ 0→0.25 │ 0.5→0.75│complete│ (opacity=1)                   │
│        │ Slide  │ y=0.1→ │ y=0→0  │                                │
│        │ start  │ 0.05   │        │                                │
└────────────────────────────────────────────────────────────────────┘
                Duration: 400ms, Curve: easeIn

SCROLL SYNCHRONIZATION:
┌────────────────────────────────────────────────────────────────────┐
│ 0ms    │ 100ms  │ 200ms  │ 300ms  │ 400ms                         │
│ ────────────────────────────────────────────────────────           │
│ Tap    │ Scroll │ Scroll │ Scroll │ Complete                       │
│ card   │ starts │ 33%    │ 66%    │ + Reset flag                   │
│        │        │        │        │ (after 100ms)                  │
└────────────────────────────────────────────────────────────────────┘
                Duration: 300ms, Curve: easeInOut

═══════════════════════════════════════════════════════════════════════
                         STATE MANAGEMENT
═══════════════════════════════════════════════════════════════════════

┌─────────────────────────────────────────────────────────────────────┐
│                    STATE VARIABLES & LIFECYCLE                      │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│ initState():                                                        │
│   ├── Create _scrollController + add listener                      │
│   ├── Create _navScrollController                                  │
│   ├── Initialize _itemKeys[i] = GlobalKey() for each subcategory   │
│   └── Set _selectedSubcategoryIndex = 0                            │
│                                                                     │
│ _onScroll():                                                        │
│   ├── Check if _isProgrammaticScroll (if yes, return early)        │
│   ├── Cancel existing _scrollDebounceTimer                         │
│   └── Start new Timer(100ms) → _updateSelectedSubcategoryFromScroll│
│                                                                     │
│ _updateSelectedSubcategoryFromScroll():                             │
│   ├── For each subcategory section:                                │
│   │   ├── Get GlobalKey.currentContext                             │
│   │   ├── Get RenderBox from context                               │
│   │   ├── Calculate position using localToGlobal()                 │
│   │   ├── Check if section is in viewport (y ≤ 120 && y+height > 120)│
│   │   └── If yes, update _selectedSubcategoryIndex + scroll nav    │
│   └── setState() to trigger rebuild                                │
│                                                                     │
│ _onSubcategoryTapped(index):                                        │
│   ├── HomigoHaptics.lightImpact()                                  │
│   ├── setState: _selectedSubcategoryIndex = index                  │
│   ├── Set _isProgrammaticScroll = true                             │
│   ├── Calculate target scroll offset from GlobalKey position       │
│   ├── animateTo(targetOffset, 300ms, easeInOut)                    │
│   └── After animation + 100ms: _isProgrammaticScroll = false       │
│                                                                     │
│ dispose():                                                          │
│   ├── _scrollController.dispose()                                  │
│   ├── _navScrollController.dispose()                               │
│   └── _scrollDebounceTimer?.cancel()                               │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘

═══════════════════════════════════════════════════════════════════════
                       KEY MEASUREMENTS
═══════════════════════════════════════════════════════════════════════

Subcategory Card Dimensions:
┌────────────────────────────────────┐
│     120px width                    │
│  ┌──────────────────────────────┐  │
│  │                              │  │
│  │      AI Image                │  │
│  │                              │  │ 76px
│  │  ┌────────────────────────┐ │  │ height
│  │  │  Gradient Scrim        │ │  │
│  │  │  Subcategory Name      │ │  │
│  │  └────────────────────────┘ │  │
│  └──────────────────────────────┘  │
└────────────────────────────────────┘
Gap: 12px between cards
Padding: 16px horizontal on list

Service Card Dimensions:
┌────────────────────────────────────────────────────────────┐
│ 16px padding all around                                    │
│  ┌────┐  Service Name (titleMedium, bold)      [ADD]      │
│  │ 80 │  ₹500 (primary) • 30 mins (secondary)    72px     │
│  │ x  │  Short description text...                         │
│  │ 80 │  (bodySmall, onSurfaceVariant)                    │
│  └────┘                                                    │
│  16px gap                                                  │
└────────────────────────────────────────────────────────────┘

Sticky Navigator Height: 100px
Hero Image Height: 200px (expanded)
Breadcrumb Height: ~60px

═══════════════════════════════════════════════════════════════════════
                     PERFORMANCE CONSIDERATIONS
═══════════════════════════════════════════════════════════════════════

Optimizations Implemented:
✅ Debounced scroll listener (100ms) - prevents excessive calculations
✅ Const constructors where possible - reduces rebuilds
✅ Separate StatefulWidgets for cards - isolated state updates
✅ Animation controllers properly disposed - no memory leaks
✅ GlobalKeys only for sections - minimal overhead
✅ Programmatic scroll flag - prevents infinite scroll loops
✅ Image caching via Image.network() - automatic caching

Performance Metrics (Target):
- Initial render: < 100ms
- Scroll FPS: 60fps (16.67ms per frame)
- Animation FPS: 60fps
- Memory usage: < 50MB for page
- Image load time: < 500ms (with cache)

Potential Bottlenecks:
⚠️ GlobalKey position calculation on scroll (mitigated by debouncing)
⚠️ Large number of service cards (>50) - consider virtualization
⚠️ High-res images without optimization - use WebP, max 200KB
⚠️ Multiple simultaneous animations - use RepaintBoundary if needed

═══════════════════════════════════════════════════════════════════════
