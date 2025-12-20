import 'package:flutter/material.dart';
import 'services/menu_service.dart';
import 'services/initialize_data_service.dart';
import 'models/menu_category_model.dart';
import 'models/modifier_model.dart';

class DebugMenuPage extends StatefulWidget {
  const DebugMenuPage({super.key});

  @override
  State<DebugMenuPage> createState() => _DebugMenuPageState();
}

class _DebugMenuPageState extends State<DebugMenuPage> {
  final MenuService _menuService = MenuService();
  final InitializeDataService _initService = InitializeDataService();
  List<MenuCategory> _categories = [];
  Map<String, List<Modifier>> _modifiers = {};
  bool _isLoading = false;
  String _statusMessage = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Loading data...';
    });

    try {
      final categories = await _menuService.getCategories();
      final modifiers = await _menuService.getAllModifiers();

      setState(() {
        _categories = categories;
        _modifiers = modifiers;
        _statusMessage = 'Data loaded successfully!';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _statusMessage = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _initializeData() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Initializing data...';
    });

    try {
      await _menuService.initializeMenuData();
      setState(() {
        _statusMessage = 'Data initialized! Reloading...';
      });
      await _loadData();
    } catch (e) {
      setState(() {
        _statusMessage = 'Error initializing: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _forceReinitialize() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Force re-initializing data...';
    });

    try {
      await _initService.forceReinitialize();
      setState(() {
        _statusMessage = 'Data force re-initialized! Reloading...';
      });
      await _loadData();
    } catch (e) {
      setState(() {
        _statusMessage = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Debug Menu Data'),
        backgroundColor: const Color(0xFF5E8A75),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status message
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _statusMessage,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _initializeData,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF5E8A75),
                          ),
                          child: const Text('Initialize Data'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _forceReinitialize,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                          child: const Text('Force Re-init'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _loadData,
                      child: const Text('Reload Data'),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Categories section
                  Text(
                    'Categories (${_categories.length})',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_categories.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('No categories found. Click "Initialize Data" to create them.'),
                    )
                  else
                    ..._categories.map((category) {
                      return Card(
                        child: ListTile(
                          leading: category.imagePath.isNotEmpty
                              ? Image.asset(
                                  category.imagePath,
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      width: 50,
                                      height: 50,
                                      color: Colors.grey.shade300,
                                      child: const Icon(Icons.error),
                                    );
                                  },
                                )
                              : null,
                          title: Text(category.name),
                          subtitle: Text('ID: ${category.id}\nPath: ${category.imagePath}'),
                          trailing: Text('Order: ${category.sortOrder}'),
                        ),
                      );
                    }).toList(),
                  const SizedBox(height: 24),

                  // Modifiers section
                  Text(
                    'Modifiers by Type',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_modifiers.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('No modifiers found. Click "Initialize Data" to create them.'),
                    )
                  else
                    ..._modifiers.entries.map((entry) {
                      return ExpansionTile(
                        title: Text('${entry.key} (${entry.value.length})'),
                        children: entry.value.map((modifier) {
                          return ListTile(
                            dense: true,
                            leading: modifier.imagePath.isNotEmpty
                                ? Image.asset(
                                    modifier.imagePath,
                                    width: 40,
                                    height: 40,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        width: 40,
                                        height: 40,
                                        color: Colors.grey.shade300,
                                        child: const Icon(Icons.error, size: 20),
                                      );
                                    },
                                  )
                                : null,
                            title: Text(modifier.name),
                            subtitle: Text('Path: ${modifier.imagePath}'),
                            trailing: Text('\$${modifier.price.toStringAsFixed(2)}'),
                          );
                        }).toList(),
                      );
                    }).toList(),
                ],
              ),
            ),
    );
  }
}
