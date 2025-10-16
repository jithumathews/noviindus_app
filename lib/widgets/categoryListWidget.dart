import 'package:flutter/material.dart';
import 'package:noviindus/models/categoryModel.dart';

class CategoryListWidget extends StatefulWidget {
  final List<Categories> categories;

  const CategoryListWidget({
    Key? key,
    required this.categories,
  }) : super(key: key);

  @override
  State<CategoryListWidget> createState() => _CategoryListWidgetState();
}

class _CategoryListWidgetState extends State<CategoryListWidget> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    // Add default categories
    final allCategories = [
      {'title': 'Explore', 'id': -1},
      {'title': 'Trending', 'id': -2},
      {'title': 'All Categories', 'id': -3},
      ...widget.categories.map((c) => {'title': c.title, 'id': c.id}).toList(),
    ];

    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: allCategories.length,
        itemBuilder: (context, index) {
          final category = allCategories[index];
          final isSelected = _selectedIndex == index;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedIndex = index;
              });
            },
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? Colors.red : Colors.transparent,
                border: Border.all(
                  color: isSelected ? Colors.red : Colors.grey[700]!,
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Center(
                child: Text(
                  category['title'].toString(),
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey[400],
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}