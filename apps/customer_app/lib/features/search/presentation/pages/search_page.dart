import 'package:flutter/material.dart';
import '../../../services/presentation/pages/service_detail_page.dart';

/// Search page for finding services and providers
class SearchPage extends StatefulWidget {
  final String? initialQuery;

  const SearchPage({super.key, this.initialQuery});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _searchController = TextEditingController();
  bool _isLoading = false;
  String? _activeCategory;

  // Full list of services to search (mirrors Home, plus a few extras)
  final List<_Service> _allServices = const [
    _Service(
      title: 'AC Service & Repair',
      provider: 'CoolCare',
      rating: 4.7,
      priceLabel: '₹89+',
      icon: Icons.ac_unit,
      description: 'Professional AC installation, maintenance, and repair services',
      category: 'AC',
      gradient: LinearGradient(
        colors: [Color(0xFF4FC3F7), Color(0xFF29B6F6)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    _Service(
      title: 'Express Home Cleaning',
      provider: 'CleanCo Services',
      rating: 4.8,
      priceLabel: '₹59+',
      icon: Icons.cleaning_services,
      description: 'Quick and thorough cleaning services for your home',
      category: 'Cleaning',
      gradient: LinearGradient(
        colors: [Color(0xFF66BB6A), Color(0xFF4CAF50)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    _Service(
      title: 'Plumbing Services',
      provider: 'Fix-It Pros',
      rating: 4.9,
      priceLabel: '₹79+',
      icon: Icons.plumbing,
      description: 'Expert plumbing repairs and installations',
      category: 'Plumbing',
      gradient: LinearGradient(
        colors: [Color(0xFFFF7043), Color(0xFFFF5722)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    _Service(
      title: 'Electrical Services',
      provider: 'ElectroTech',
      rating: 4.7,
      priceLabel: '₹69+',
      icon: Icons.electrical_services,
      description: 'Electrical repairs, wiring, and installations',
      category: 'Electrical',
      gradient: LinearGradient(
        colors: [Color(0xFFFFB74D), Color(0xFFFF9800)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    _Service(
      title: 'Painting Services',
      provider: 'ColorCraft',
      rating: 4.6,
      priceLabel: '₹49+',
      icon: Icons.format_paint,
      description: 'Interior and exterior painting by professionals',
      category: 'Painting',
      gradient: LinearGradient(
        colors: [Color(0xFFBA68C8), Color(0xFF9C27B0)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    _Service(
      title: 'Carpentry Work',
      provider: 'WoodWorks',
      rating: 4.5,
      priceLabel: '₹59+',
      icon: Icons.handyman,
      description: 'Custom woodwork and furniture repairs',
      category: 'Carpentry',
      gradient: LinearGradient(
        colors: [Color(0xFF8D6E63), Color(0xFF5D4037)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      _searchController.text = widget.initialQuery!;
      // Trigger initial search
      Future.microtask(() => _performSearch(widget.initialQuery!));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Services'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search for services...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            setState(() {
                              _searchController.clear();
                              _activeCategory = null;
                            });
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (value) {
                  setState(() {});
                },
                onSubmitted: (value) {
                  _performSearch(value);
                },
              ),
            ),
            
            // Search Results
            Expanded(
              child: _searchController.text.isEmpty && _activeCategory == null
                  ? _buildCategories()
                  : _buildSearchResults(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategories() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Popular Categories',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _CategoryChip(icon: Icons.cleaning_services, label: 'Cleaning', color: Colors.blue, onTap: _onCategorySelected),
              _CategoryChip(icon: Icons.plumbing, label: 'Plumbing', color: Colors.orange, onTap: _onCategorySelected),
              _CategoryChip(icon: Icons.electrical_services, label: 'Electrical', color: Colors.yellow, onTap: _onCategorySelected),
              _CategoryChip(icon: Icons.carpenter, label: 'Carpentry', color: Colors.brown, onTap: _onCategorySelected),
              _CategoryChip(icon: Icons.ac_unit, label: 'AC', color: Colors.lightBlue, onTap: _onCategorySelected),
              _CategoryChip(icon: Icons.format_paint, label: 'Painting', color: Colors.purple, onTap: _onCategorySelected),
              _CategoryChip(icon: Icons.build, label: 'Repairs', color: Colors.red, onTap: _onCategorySelected),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    final query = _searchController.text.trim().toLowerCase();
    final filtered = _allServices.where((s) {
      final matchesQuery = query.isEmpty
          ? true
          : s.title.toLowerCase().contains(query) ||
              s.provider.toLowerCase().contains(query) ||
              s.description.toLowerCase().contains(query) ||
              s.category.toLowerCase().contains(query);
      final matchesCategory = _activeCategory == null
          ? true
          : s.category.toLowerCase() == _activeCategory!.toLowerCase();
      return matchesQuery && matchesCategory;
    }).toList();

    if (filtered.isEmpty) {
      return const Center(
        child: Text('No services found. Try a different keyword.'),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        children: [
          for (final s in filtered)
            _ServiceCard(
              title: s.title,
              provider: s.provider,
              rating: s.rating,
              price: s.priceLabel,
              image: s.icon,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ServiceDetailPage(
                      serviceName: s.title,
                      serviceDescription: s.description,
                      serviceIcon: s.icon,
                      serviceGradient: s.gradient,
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  void _performSearch(String query) {
    setState(() {
      _isLoading = true;
    });

    // TODO: Implement actual search logic
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  void _onCategorySelected(String label) {
    setState(() {
      _activeCategory = label;
    });
  }
}

class _CategoryChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final void Function(String label)? onTap;

  const _CategoryChip({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onTap?.call(label),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          border: Border.all(color: color.withValues(alpha: 0.3)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final String title;
  final String provider;
  final double rating;
  final String price;
  final IconData image;
  final VoidCallback? onTap;

  const _ServiceCard({
    required this.title,
    required this.provider,
    required this.rating,
    required this.price,
    required this.image,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  image,
                  color: Theme.of(context).primaryColor,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      provider,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          rating.toString(),
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        const Spacer(),
                        Text(
                          price,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Service {
  final String title;
  final String provider;
  final double rating;
  final String priceLabel;
  final IconData icon;
  final String description;
  final String category;
  final Gradient gradient;

  const _Service({
    required this.title,
    required this.provider,
    required this.rating,
    required this.priceLabel,
    required this.icon,
    required this.description,
    required this.category,
    required this.gradient,
  });
}