import 'package:flutter/material.dart';

// Screens
import '../../data/item_repository.dart';
import '../item_list_screen.dart';
import '../edit_screen.dart';
import '../project_list_screen.dart';

// Data models
import '../../models/item.dart';

class MainTabsSection extends StatefulWidget {
  const MainTabsSection({super.key});

  @override
  State<MainTabsSection> createState() => _MainTabsSectionState();
}

class _MainTabsSectionState extends State<MainTabsSection> {
  Item? _selectedItem;
  int? _selectedProjectId;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4, // must match the number of tabs AND pages below
      child: Column(
        children: [
          // 1. Carousel
          SizedBox(
            height: 160,
            child: CarouselView(
              itemExtent: 600, // width of each card
              children: List.generate(
                5,
                    (i) => Container(
                  color: Colors.primaries[i],
                  alignment: Alignment.center,
                  child: Text('Card ${i + 1}'),
                ),
              ),
            ),
          ),

          // 2. Tabs
          const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.trending_up), text: 'For You'),
              Tab(icon: Icon(Icons.folder), text: 'Projects'),
              Tab(icon: Icon(Icons.list), text: 'Items'),
              Tab(icon: Icon(Icons.edit), text: 'Edit'),
            ],
          ),

          // 3. Pages that fill the rest
          Expanded(
            child: TabBarView(
              children: [
                const Center(child: Text('For You')),
                Builder(
                  builder: (BuildContext context) {
                    return ProjectListScreen(
                      onProjectSelected: (project) {
                        setState(() {
                          _selectedProjectId = project?.id;
                          if(_selectedItem != null){
                            _selectedItem!.projectId = _selectedProjectId;
                          }
                        });
                        // Navigate to the Items tab
                        DefaultTabController.of(context).animateTo(2);
                      },
                    );
                  },
                ),
                Builder(
                  builder: (BuildContext context) {
                    return ItemListScreen(
                      projectId: _selectedProjectId,
                      onItemSelected: (item) {
                        setState(() {
                          _selectedItem = item;
                        });
                        
                        // Pull the latest version from the server
                        ItemRepository.repository.fetchItemById(item.id).then((_) {
                          if (mounted) {
                            setState(() {
                              _selectedItem = ItemRepository.repository.getItemById(item.id);
                            });
                          }
                        });
                        
                        DefaultTabController.of(context).animateTo(3);
                      },
                    );
                  },
                ),
                EditScreen(
                  key: _selectedItem != null ? ValueKey(_selectedItem!.id) : const ValueKey('new_item'),
                  item: _selectedItem,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}