import 'package:flutter/material.dart';

import '../data/item_repository.dart';
import '../widgets/pill_box.dart';
import '../models/item.dart';
import '../data/project_repository.dart';

class ItemListScreen extends StatefulWidget {
  final Function(Item) onItemSelected;
  final int? projectId;

  const ItemListScreen({
    super.key,
    required this.onItemSelected,
    this.projectId,
  });

  @override
  State<ItemListScreen> createState() => _ItemListScreenState();
}

class _ItemListScreenState extends State<ItemListScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Item> _filteredItems = [];

  @override
  void initState() {
    super.initState();
    // Fetch items from the repository, which is wired to the ApiService
    ItemRepository.repository.fetchItems(projectId: widget.projectId).then((_) {
      _updateFilteredItems();
    });
    _searchController.addListener(() => _updateFilteredItems());
  }

  void _updateFilteredItems() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredItems = ItemRepository.repository.items.where((item) {
        final title = item.title?.value ?? '';
        return title.toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ItemRepository.repository,
      builder: (context, _) {
        if (_filteredItems.isEmpty) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.nineteen_mp, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    widget.projectId == null
                      ? 'No items found in the database.'
                      : 'No items found for this project.',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.projectId == null
                      ? 'Ensure your credentials are correct and the API is reachable.'
                      : 'This project does not have any items yet.',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(widget.projectId == null
                ? 'Database Items'
                : 'Project: ${ProjectRepository.repository.projects.firstWhere((p) => p.id == widget.projectId)?.titleText.value ?? 'Unknown'}'),
            elevation: 0,
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search items...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: _filteredItems.length,
                  itemBuilder: (context, index) {
                    final item = _filteredItems[index];
                    return Container(
                      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ListTile(
                        onTap: () {
                          widget.onItemSelected(item);
                        },
                        leading: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: item.statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        title: Text(
                          item.title?.value ?? 'No Title',
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text('Status: '),
                                PillBox(
                                  status: item.progressStatus,
                                  onTap: () {
                                    widget.onItemSelected(item);
                                  },
                                ),
                              ],
                            ),
                            if (item.itemType == ItemType.SUBTASK)
                              DropdownButton<int>(
                                value: item.parentId,
                                isExpanded: true,
                                hint: const Text('Select Parent'),
                                onChanged: (int? newParentId) {
                                  if (newParentId != null) {
                                    Item newItem = Item(
                                      id: item.id,
                                      title: item.title,
                                      priority: item.priority,
                                      progressStatus: item.progressStatus,
                                      itemType: item.itemType,
                                      projectId: item.projectId,
                                      parentId: newParentId,
                                    );
                                    ItemRepository.repository.updateItem(newItem);
                                  }
                                },
                                items: ItemRepository.repository.items
                                    .where((i) => i.itemType != ItemType.SUBTASK)
                                    .map((i) => DropdownMenuItem(
                                          value: i.id,
                                          child: Text(i.title?.value ?? 'Unnamed'),
                                        ))
                                    .toList(),
                              ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'P${item.priority ?? '-'}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                await ItemRepository.repository.deleteItem(item.id);
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Item deleted successfully')),
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
