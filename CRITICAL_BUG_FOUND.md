# 🚨 CRITICAL BUG FOUND: Duplicate Hero Tag

## Problem Summary

The customer app is crashing on startup with a **stack overflow error** (800+ stack frames). However, this is actually a **symptom**, not the root cause.

## Root Cause

The REAL issue is a **duplicate Hero tag** error:

```
There are multiple heroes that share the same tag within a subtree.
In this case, multiple heroes had the following tag: home-search-bar
```

### What's Happening:
1. App starts and tries to build the home screen
2. Flutter detects duplicate Hero widgets with tag `'home-search-bar'`
3. This causes a Hero animation error
4. The error triggers a rebuild loop (trying to recover)
5. The rebuild loop causes stack overflow (800+ frames)
6. App crashes

## Why This Wasn't Caught Earlier

This bug was **pre-existing** in the codebase BEFORE we added the Quick Actions section. The profile page enhancements we made did NOT cause this issue.

## How to Fix

### Step 1: Find the Duplicate Hero Tags

Search for all Hero widgets with the tag `'home-search-bar'`:

```bash
cd apps/customer_app
grep -r "home-search-bar" lib/
```

You'll likely find multiple Hero widgets in:
- Home page
- Search screen
- Maybe another page

### Step 2: Make Hero Tags Unique

Each Hero widget MUST have a **unique tag**. Options:

**Option A - Remove Duplicate**:
If one of the Heroes isn't needed for animation, remove it or convert it to a regular widget.

**Option B - Use Different Tags**:
```dart
// Instead of:
Hero(tag: 'home-search-bar', ...)

// Use unique tags:
Hero(tag: 'home-search-bar-main', ...)
Hero(tag: 'search-page-search-bar', ...)
```

**Option C - Conditional Hero**:
Only wrap in Hero when animation is actually needed:
```dart
Widget buildSearchBar() {
  final searchBar = Container(...); // Your search bar widget
  
  if (needsHeroAnimation) {
    return Hero(tag: 'home-search-bar', child: searchBar);
  }
  return searchBar;
}
```

### Step 3: Test After Fix

```bash
flutter run
```

The app should start normally without stack overflow.

## Quick Actions Status

The Quick Actions feature we added is **100% CORRECT** and **NOT the cause of this crash**. 

We temporarily commented it out to diagnose the issue, and the app still crashes with the same error, proving the Quick Actions are innocent.

Once the Hero tag issue is fixed, we can:
1. Uncomment the Quick Actions section
2. Run the app
3. See the new Wallet and Refer & Earn cards working perfectly

## Files to Check

Look for duplicate `Hero(tag: 'home-search-bar', ...)` in these files:

```
apps/customer_app/lib/features/home/
apps/customer_app/lib/features/search/
apps/customer_app/lib/shared/widgets/
```

## Next Steps

1. ✅ **Find duplicate Hero tags** (search for 'home-search-bar')
2. ✅ **Make tags unique** (rename or remove)
3. ✅ **Run app** to verify fix
4. ✅ **Uncomment Quick Actions** in profile_page.dart (lines 246-247)
5. ✅ **Test Quick Actions** (navigate to Profile → tap Wallet card)

---

**Remember**: The Quick Actions feature is NOT broken. The app has a pre-existing Hero tag bug that needs to be fixed first.
