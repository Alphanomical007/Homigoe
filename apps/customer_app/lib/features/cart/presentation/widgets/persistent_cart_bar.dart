import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/cart_provider.dart';
import '../pages/cart_page.dart';

/// Swiggy / Zomato–style persistent bottom cart bar.
///
/// Slides up when items are added, shows item count + total on the left
/// and a bold "View Cart →" pill on the right, with a subtle pulsing
/// highlight on first appearance.
class PersistentCartBar extends ConsumerStatefulWidget {
  const PersistentCartBar({super.key});

  @override
  ConsumerState<PersistentCartBar> createState() => _PersistentCartBarState();
}

class _PersistentCartBarState extends ConsumerState<PersistentCartBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _scaleAnim = Tween<double>(begin: 1.0, end: 1.06).animate(
        CurvedAnimation(parent: _pulse, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  int _lastCount = 0;
  void _maybeAnimate(int count) {
    if (count > _lastCount && count > 0) {
      _pulse.forward().then((_) => _pulse.reverse());
    }
    _lastCount = count;
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final hasItems = cart.isNotEmpty;
    _maybeAnimate(cart.itemCount);

    final bottomPad = MediaQuery.of(context).viewPadding.bottom;

    return AnimatedSlide(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      offset: hasItems ? Offset.zero : const Offset(0, 1),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 250),
        opacity: hasItems ? 1.0 : 0.0,
        child: hasItems
            ? GestureDetector(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const CartPage())),
                child: Container(
                  padding: EdgeInsets.only(bottom: bottomPad),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1BA672),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF1BA672)
                            .withValues(alpha: 0.35),
                        blurRadius: 18,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: ScaleTransition(
                      scale: _scaleAnim,
                      child: Row(
                        children: [
                          // ── Left: item count badge ──
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color:
                                  Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                    Icons.shopping_bag_rounded,
                                    color: Colors.white,
                                    size: 18),
                                const SizedBox(width: 6),
                                Text(
                                  '${cart.itemCount}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),

                          // ── Center: price + "plus taxes" ──
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '₹${cart.subtotal.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 17,
                                  ),
                                ),
                                Text(
                                  'plus taxes',
                                  style: TextStyle(
                                    color: Colors.white
                                        .withValues(alpha: 0.7),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // ── Right: View Cart → ──
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'View Cart',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                  letterSpacing: 0.3,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: Colors.white
                                      .withValues(alpha: 0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.arrow_forward_rounded,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}
