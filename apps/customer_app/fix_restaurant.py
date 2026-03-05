import codecs
with codecs.open('lib/features/categories/presentation/pages/restaurant_menu_page.dart', 'r', 'utf-8') as f:
    text = f.read()

text = text.replace("'$200", "'₹200")
text = text.replace("$120", "₹120")
text = text.replace("'\\$${", "'₹${")
text = text.replace("$24.00", "₹24.00")

if 'cart_provider.dart' not in text:
    text = text.replace(
        "import '../../domain/models/service.dart';",
        "import '../../domain/models/service.dart';\nimport '../../../cart/application/cart_provider.dart';\nimport '../../../cart/presentation/widgets/persistent_cart_bar.dart';"
    )

text = text.replace("bottomSheet: _buildViewCartBottom(theme),", "bottomNavigationBar: const PersistentCartBar(),")

add_target = """child: Text(
                          'ADD',"""
add_rep = """child: GestureDetector(
                          onTap: () {
                            HomigoeHaptics.selectionChanged();
                            final subService = widget.restaurant.toSubService();
                            ref.read(cartProvider.notifier).addItem(
                              subService.copyWith(name: '${widget.restaurant.name} Item $index', price: widget.restaurant.basePrice + (index * 10))
                            );
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to cart'), duration: Duration(seconds: 1)));
                          },
                          child: Text(
                            'ADD',"""
text = text.replace(add_target, add_rep)

container_target = """child: Text(
                            'ADD',
                            style: TextStyle(color: Colors.green[700], fontWeight: FontWeight.w900, fontSize: 16),
                          ),
                        ),
                      ),
                    )"""
container_rep = """child: Text(
                            'ADD',
                            style: TextStyle(color: Colors.green[700], fontWeight: FontWeight.w900, fontSize: 16),
                          ),
                        ),
                      ),
                      ),
                    )"""
text = text.replace(container_target, container_rep)

with codecs.open('lib/features/categories/presentation/pages/restaurant_menu_page.dart', 'w', 'utf-8') as f:
    f.write(text)
