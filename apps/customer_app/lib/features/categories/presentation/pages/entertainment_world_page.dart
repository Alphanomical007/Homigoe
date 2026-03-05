import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../domain/models/main_category.dart';
import '../../domain/models/service.dart';
import '../../domain/models/sub_category.dart';
import '../../../cart/presentation/widgets/persistent_cart_bar.dart';
import 'service_overview_page.dart';

/* ────────────────────────────────────────────────────────────────────────
   BookMyShow-style Entertainment World Page
   • Dark cinematic theme (deep purple-black)
   • "Now Showing" large carousel with movie posters
   • Format / language badges
   • Filter chips (Movies · Events · Plays · Sports)
   • "Coming Soon" section with release-date cards
   • Trending section with mini posters
   • Nearby venues / theatres
   ──────────────────────────────────────────────────────────────────── */

const _kBG = Color(0xFF0F0F1A);
const _kSurface = Color(0xFF1A1A2E);
const _kAccent = Color(0xFFE94560);
const _kGold = Color(0xFFFFD700);
const _kCardBg = Color(0xFF232340);

const _kFilterLabels = ['All', 'Movies', 'Events', 'Plays', 'Sports'];

class EntertainmentWorldPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  const EntertainmentWorldPage({super.key, required this.mainCategory});

  @override
  ConsumerState<EntertainmentWorldPage> createState() =>
      _EntertainmentWorldPageState();
}

class _EntertainmentWorldPageState
    extends ConsumerState<EntertainmentWorldPage> {
  int _filterIdx = 0;
  final _posterCtrl = PageController(viewportFraction: 0.72);
  int _posterPage = 0;

  List<SubCategory> get _subs => widget.mainCategory.subCategories;
  List<Service> get _allItems => _subs.expand((s) => s.services).toList();
  List<Service> get _nowShowing =>
      _allItems.where((s) => !s.isNew || s.isPopular).take(6).toList();
  List<Service> get _comingSoon =>
      _allItems.where((s) => s.isNew).take(6).toList();
  List<Service> get _trending =>
      _allItems.where((s) => s.isPopular).take(8).toList();

  @override
  void dispose() {
    _posterCtrl.dispose();
    super.dispose();
  }

  // ── BUILD ─────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: _kBG,
        body: CustomScrollView(
          slivers: [
            _buildHeader(),
            _buildFilterChips(),
            if (_nowShowing.isNotEmpty) _buildNowShowing(),
            if (_trending.isNotEmpty) _buildTrending(),
            if (_comingSoon.isNotEmpty) _buildComingSoon(),
            _buildVenues(),
            const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
          ],
        ),
        bottomNavigationBar: const PersistentCartBar(),
      ),
    );
  }

  // ── HEADER ────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return SliverAppBar(
      expandedHeight: 120,
      pinned: true,
      elevation: 0,
      backgroundColor: _kSurface,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text('Movies & Events',
          style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 18)),
      actions: [
        IconButton(
          icon: const Icon(Icons.search, color: Colors.white),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.notifications_none, color: Colors.white70),
          onPressed: () {},
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1F0A3C), _kSurface],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Text(
                  'Book tickets for movies, events & more',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── FILTER CHIPS ──────────────────────────────────────────────────

  Widget _buildFilterChips() {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 52,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          itemCount: _kFilterLabels.length,
          itemBuilder: (_, i) {
            final sel = i == _filterIdx;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () {
                  HomigoeHaptics.selectionChanged();
                  setState(() => _filterIdx = i);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: sel ? _kAccent : _kCardBg,
                    borderRadius: BorderRadius.circular(20),
                    border: sel
                        ? null
                        : Border.all(
                            color: Colors.white.withValues(alpha: 0.1)),
                  ),
                  child: Text(
                    _kFilterLabels[i],
                    style: TextStyle(
                      color: sel
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.7),
                      fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ── NOW SHOWING CAROUSEL ──────────────────────────────────────────

  Widget _buildNowShowing() {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader('Now Showing', icon: Icons.play_circle_fill),
          SizedBox(
            height: 340,
            child: PageView.builder(
              controller: _posterCtrl,
              onPageChanged: (i) => setState(() => _posterPage = i),
              itemCount: _nowShowing.length,
              itemBuilder: (_, i) => _buildMoviePoster(_nowShowing[i], i),
            ),
          ),
          // Page indicator
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _nowShowing.length,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _posterPage ? 20 : 6,
                height: 6,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  color: i == _posterPage
                      ? _kAccent
                      : Colors.white.withValues(alpha: 0.2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoviePoster(Service movie, int index) {
    final rating = movie.rating > 0
        ? movie.rating.toStringAsFixed(1)
        : null;
    final genres = movie.badges.isNotEmpty
        ? movie.badges.take(3).join(' · ')
        : movie.description.split('.').first;
    // Derive language/format from variants or badges
    final formats = movie.variants.isNotEmpty
        ? movie.variants.map((v) => v.name).take(3).join(' | ')
        : null;

    return GestureDetector(
      onTap: () => _openDetail(movie),
      child: AnimatedBuilder(
        animation: _posterCtrl,
        builder: (context, child) {
          double scale = 1.0;
          if (_posterCtrl.position.haveDimensions) {
            final page = _posterCtrl.page ?? _posterPage.toDouble();
            scale = (1 - (page - index).abs() * 0.15).clamp(0.85, 1.0);
          }
          return Transform.scale(scale: scale, child: child);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: _kCardBg,
              boxShadow: [
                BoxShadow(
                  color: _kAccent.withValues(alpha: 0.15),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Poster image
                Expanded(
                  flex: 7,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: _kSurface,
                          image: movie.imageUrl.isNotEmpty
                              ? DecorationImage(
                                  image: NetworkImage(movie.imageUrl),
                                  fit: BoxFit.cover)
                              : null,
                        ),
                        child: movie.imageUrl.isEmpty
                            ? const Icon(Icons.movie,
                                color: Colors.white24, size: 48)
                            : null,
                      ),
                      // Gradient overlay at bottom
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        height: 60,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                _kCardBg.withValues(alpha: 0.95),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Rating badge
                      if (rating != null)
                        Positioned(
                          top: 10,
                          right: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.star,
                                    color: _kGold, size: 14),
                                const SizedBox(width: 3),
                                Text(rating,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800)),
                              ],
                            ),
                          ),
                        ),
                      // Certification badge
                      if (movie.badges.isNotEmpty)
                        Positioned(
                          top: 10,
                          left: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: _kAccent,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              movie.badges.first.toUpperCase(),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                // Movie info
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(movie.name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w800),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      Text(genres,
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.5),
                              fontSize: 11),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      if (formats != null) ...[
                        const SizedBox(height: 4),
                        Text(formats,
                            style: const TextStyle(
                                color: _kAccent,
                                fontSize: 10,
                                fontWeight: FontWeight.w600)),
                      ],
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            '\u20B9${movie.basePrice.toStringAsFixed(0)} onwards',
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 12,
                                fontWeight: FontWeight.w700),
                          ),
                          const Spacer(),
                          Icon(Icons.access_time,
                              size: 12,
                              color: Colors.white.withValues(alpha: 0.4)),
                          const SizedBox(width: 3),
                          Text(movie.formattedDuration,
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.4),
                                  fontSize: 11)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── TRENDING ──────────────────────────────────────────────────────

  Widget _buildTrending() {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader('Trending Now', icon: Icons.local_fire_department),
          SizedBox(
            height: 190,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              itemCount: _trending.length,
              itemBuilder: (_, i) => _buildMiniPoster(_trending[i]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniPoster(Service movie) {
    return GestureDetector(
      onTap: () => _openDetail(movie),
      child: Container(
        width: 115,
        margin: const EdgeInsets.only(right: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Poster
            Container(
              height: 140,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: _kCardBg,
                image: movie.imageUrl.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(movie.imageUrl),
                        fit: BoxFit.cover)
                    : null,
              ),
              child: Stack(
                children: [
                  if (movie.imageUrl.isEmpty)
                    const Center(
                        child: Icon(Icons.movie,
                            color: Colors.white24, size: 28)),
                  if (movie.rating > 0)
                    Positioned(
                      bottom: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star,
                                color: _kGold, size: 10),
                            const SizedBox(width: 2),
                            Text(
                              movie.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(movie.name,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
            Text(
              '\u20B9${movie.basePrice.toStringAsFixed(0)}',
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  // ── COMING SOON ───────────────────────────────────────────────────

  Widget _buildComingSoon() {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader('Coming Soon', icon: Icons.upcoming),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              children:
                  _comingSoon.map((m) => _buildComingSoonCard(m)).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComingSoonCard(Service movie) {
    final rng = Random(movie.id.hashCode);
    final day = rng.nextInt(28) + 1;
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final releaseDate = '$day ${months[rng.nextInt(12)]}';

    return GestureDetector(
      onTap: () => _openDetail(movie),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _kCardBg,
          borderRadius: BorderRadius.circular(14),
          border:
              Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Row(
          children: [
            // Thumbnail
            Container(
              width: 65,
              height: 85,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: _kSurface,
                image: movie.imageUrl.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(movie.imageUrl),
                        fit: BoxFit.cover)
                    : null,
              ),
              child: movie.imageUrl.isEmpty
                  ? const Icon(Icons.movie,
                      color: Colors.white24, size: 22)
                  : null,
            ),
            const SizedBox(width: 12),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(movie.name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  if (movie.badges.isNotEmpty)
                    Text(
                      movie.badges.take(3).join(' · '),
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 11),
                    ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.calendar_today,
                          size: 11,
                          color: Colors.white.withValues(alpha: 0.4)),
                      const SizedBox(width: 4),
                      Text(releaseDate,
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.6),
                              fontSize: 11,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(width: 8),
                      Icon(Icons.access_time,
                          size: 11,
                          color: Colors.white.withValues(alpha: 0.4)),
                      const SizedBox(width: 3),
                      Text(movie.formattedDuration,
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.5),
                              fontSize: 11)),
                    ],
                  ),
                ],
              ),
            ),
            // Interested button
            GestureDetector(
              onTap: () {
                HomigoeHaptics.selectionChanged();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("We'll notify you when ${movie.name} is available"),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  border: Border.all(color: _kAccent),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.notifications_active,
                        color: _kAccent, size: 16),
                    SizedBox(height: 2),
                    Text('Remind',
                        style: TextStyle(
                            color: _kAccent,
                            fontSize: 9,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── VENUES / THEATRES ─────────────────────────────────────────────

  Widget _buildVenues() {
    final venues = _subs.where((s) => s.services.isNotEmpty).take(4).toList();
    if (venues.isEmpty) { return const SliverToBoxAdapter(child: SizedBox.shrink()); }

    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader('Near You', icon: Icons.location_on),
          SizedBox(
            height: 110,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              itemCount: venues.length,
              itemBuilder: (_, i) {
                final v = venues[i];
                return Container(
                  width: 200,
                  margin: const EdgeInsets.only(right: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _kCardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.06)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: _kAccent.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.theaters,
                                color: _kAccent, size: 18),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(v.name,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${v.services.length} shows available',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.4),
                            fontSize: 11),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ── HELPERS ───────────────────────────────────────────────────────

  Widget _sectionHeader(String title, {IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 12),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: _kAccent, size: 20),
            const SizedBox(width: 8),
          ],
          Text(title,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  void _openDetail(Service movie) {
    HomigoeHaptics.selectionChanged();
    final sub = _subs.firstWhere(
      (s) => s.services.contains(movie),
      orElse: () => _subs.first,
    );
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, __, ___) => ServiceOverviewPage(
          service: movie,
          mainCategory: widget.mainCategory,
          subCategory: sub,
        ),
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
      ),
    );
  }
}
