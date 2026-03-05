import codecs

groc_code = '''import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/theme/theme.dart' show HomigoeHaptics;
import '../../domain/models/main_category.dart';
import '../../domain/models/sub_category.dart';
import '../../domain/models/service.dart';

import 'service_overview_page.dart';

class GroceryWorldPage extends ConsumerStatefulWidget {
  final MainCategory mainCategory;
  const GroceryWorldPage({super.key, required this.mainCategory});

  @override
  ConsumerState<GroceryWorldPage> createState() => _GroceryWorldPageState();
}

class _GroceryWorldPageState extends ConsumerState<GroceryWorldPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scrollController,
            slivers: [
              _buildBlinkitHeader(theme),
              _buildSearchBar(theme),
              _buildQuickCategoriesGrid(theme),
              ..._buildVerticalShelves(theme),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildCartBanner(theme) ?? const SizedBox.shrink(),
          ),
        ],
      )
    );
  }

  Widget? _buildCartBanner(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: Colors.green[700],
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Text('1 item', style: TextStyle(color: Colors.white70, fontSize: 12)),
                Text('\\$ 12.00', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
            Row(
              children: const [
                Text('View Cart', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward_ios, color: Colors.white, size: 14),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildBlinkitHeader(ThemeData theme) {
    return SliverAppBar(
      pinned: true,
      elevation: 0,
      backgroundColor: theme.scaffoldBackgroundColor,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: theme.brightness == Brightness.dark ? Brightness.light : Brightness.dark,
      ),
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios_new, color: theme.colorScheme.onBackground),
        onPressed: () => Navigator.pop(context),
      ),
      title: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Delivery in 8 minutes', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900, fontSize: 18)),
                ],
              ),
              Row(
                children: [
                  Text('Home - 123 Main Street', style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor)),
                  Icon(Icons.keyboard_arrow_down, size: 14, color: theme.hintColor),
                ],
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: CircleAvatar(
            backgroundColor: theme.colorScheme.surfaceVariant,
            child: Icon(Icons.person_outline, color: theme.colorScheme.onBackground),
          ),
          onPressed: () {},
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildSearchBar(ThemeData theme) {
    return SliverToBoxAdapter(
      child: Container(
        color: theme.scaffoldBackgroundColor,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 2),
              )
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(Icons.search, color: theme.primaryColor),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  \\'Search "Milk", "Bread", "Eggs"\\',
                  style: TextStyle(color: Colors.grey[500], fontSize: 16),
                ),
              ),
              const Icon(Icons.mic, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickCategoriesGrid(ThemeData theme) {
    final subcategories = widget.mainCategory.subCategories.take(8).toList();
    if (subcategories.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 16,
          crossAxisSpacing: 12,
          childAspectRatio: 0.75,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final sub = subcategories[index];
            return GestureDetector(
              onTap: () {
                HomigoeHaptics.selectionChanged();
              },
              child: Column(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(12),
                        image: sub.imageUrl != null ? DecorationImage(image: NetworkImage(sub.imageUrl!), fit: BoxFit.cover) : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    sub.name,
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 11, fontWeight: FontWeight.w600),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            );
          },
          childCount: subcategories.length,
        ),
      ),
    );
  }

  List<Widget> _buildVerticalShelves(ThemeData theme) {
    final List<Widget> slivers = [];

    for (var sub in widget.mainCategory.subCategories) {
      if (sub.services.isEmpty) continue;

      slivers.add(
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  sub.name,
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
                Text(
                  'See All',
                  style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.w600),
                )
              ],
            ),
          ),
        ),
      );

      slivers.add(
        SliverToBoxAdapter(
          child: SizedBox(
            height: 250,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: sub.services.length,
              itemBuilder: (context, index) {
                final item = sub.services[index];
                return _buildGroceryItemCard(item, sub, theme, context);
              },
            ),
          ),
        ),
      );
    }
    return slivers;
  }

  Widget _buildGroceryItemCard(Service item, SubCategory subCategory, ThemeData theme, BuildContext context) {
    return GestureDetector(
      onTap: () {
        HomigoeHaptics.selectionChanged();
        Navigator.push(context, MaterialPageRoute(builder: (_) => ServiceOverviewPage(
          service: item,
          mainCategory: widget.mainCategory,
          subCategory: subCategory,
        )));
      },
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 120,
              width: double.infinity,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                image: item.imageUrl != null ? DecorationImage(image: NetworkImage(item.imageUrl!), fit: BoxFit.cover) : null,
              ),
              child: Align(
                alignment: Alignment.topRight,
                child: item.imageUrl != null ? const SizedBox.shrink() : Icon(Icons.image, color: Colors.grey[400], size: 40),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.timer, size: 10, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text('8 MINS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey[600])),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.name,
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, fontSize: 13),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '1 unit',
                    style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500]),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\\fix_food.py{item.basePrice.toStringAsFixed(2)}',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900, fontSize: 14),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.green[700]!),
                          borderRadius: BorderRadius.circular(6),
                          color: Colors.green[50],
                        ),
                        child: Text('ADD', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green[700], fontSize: 12)),
                      )
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
'''
with codecs.open('lib/features/categories/presentation/pages/grocery_world_page.dart', 'w', 'utf-8') as f:
    f.write(groc_code)
