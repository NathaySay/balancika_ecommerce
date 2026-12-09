import 'package:material_ui/material_ui.dart';
import 'package:my_ecommerces/features/ecommerce/screens/menu_screen.dart';
import 'package:provider/provider.dart';

import '../models/menu_item.dart';
import '../providers/menu_provider.dart';
import '../widgets/category_chips.dart';
import '../widgets/menu_card.dart';
import '../widgets/section_title.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MenuProvider(),
      child: const _MenuView(),
    );
  }
}

class _MenuView extends StatelessWidget {
  const _MenuView();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MenuProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Menu', style: TextStyle(fontSize: 22)),
        actions: [
          IconButton(
            icon: const Icon(Icons.home_filled),
            tooltip: 'Home',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MenuScreenEcommerce()),
              );
            },
          ),
        ],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Could not load menu: ${provider.errorMessage}'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => provider.load(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                const Divider(height: 1),
                const SizedBox(height: 12),
                CategoryChips(
                  categories: provider.categories,
                  selectedId: provider.selectedCategoryId,
                  onSelected: provider.selectCategory,
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: provider.groupedItems.isEmpty
                      ? const Center(child: Text('No menu items found.'))
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          children: [
                            for (final entry in provider.groupedItems) ...[
                              const SizedBox(height: 12),
                              SectionTitle(title: entry.key.name),
                              const SizedBox(height: 16),
                              _buildGrid(entry.value),
                            ],
                          ],
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildGrid(List<MenuItem> items) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.72,
      ),
      itemBuilder: (context, index) {
        return MenuCard(item: items[index]);
      },
    );
  }
}
