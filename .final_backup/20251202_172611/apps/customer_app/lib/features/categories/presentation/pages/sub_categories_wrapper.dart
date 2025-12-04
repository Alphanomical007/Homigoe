import 'package:flutter/material.dart';
import '../../../../config/ui_toggle.dart' show USE_V2_UI;
import '../../domain/models/main_category.dart';
import 'sub_categories_page.dart' as oldp;
import 'visual_subcategory_page.dart' as newp;

class SubCategoriesWrapper extends StatelessWidget {
  final MainCategory mainCategory;
  const SubCategoriesWrapper({super.key, required this.mainCategory});

  @override
  Widget build(BuildContext context) {
    debugPrint('UI-Toggle: SubCategoriesWrapper -> USE_V2_UI=$USE_V2_UI');
    return USE_V2_UI
        ? newp.VisualSubcategoryPage(mainCategory: mainCategory)
        : oldp.SubCategoriesPage(mainCategory: mainCategory);
  }
}
