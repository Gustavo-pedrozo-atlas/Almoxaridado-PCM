import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../services/service_locator.dart';
import 'package:fluttertoast/fluttertoast.dart';

class PartsScreen extends StatefulWidget {
  const PartsScreen({super.key});

  @override
  State<PartsScreen> createState() => _PartsScreenState();
}

class _PartsScreenState extends State<PartsScreen> {
  bool _isLoading = false;
  List<dynamic> _parts = [];
  String _searchQuery = '';
  String _selectedCategory = '';
  bool _showCriticalOnly = false;
  bool _showMinimumOnly = false;

  @override
  void initState() {
    super.initState();
    _loadParts();
  }

  Future<void> _loadParts() async {
    setState(() => _isLoading = true);
    
    try {
      final result = await serviceLocator.partsService.getParts(
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        criticalStock: _showCriticalOnly ? true : null,
        minimumStock: _showMinimumOnly ? true : null,
      );

      if (mounted) {
        setState(() {
          if (result['success'] == true) {
            _parts = result['data'] as List<dynamic>;
          } else {
            _parts = [];
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        Fluttertoast.showToast(
          msg: 'Erro ao carregar peças: ${e.toString()}',
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.TOP,
          backgroundColor: Colors.red,
        );
      }
    }
  }

  void _showAddPartDialog() {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    final quantityController = TextEditingController(text: '0');
    final minStockController = TextEditingController(text: '10');
    final locationController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nova Peça'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nome'),
              ),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Descrição'),
                maxLines: 2,
              ),
              TextField(
                controller: quantityController,
                decoration: const InputDecoration(labelText: 'Quantidade'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: minStockController,
                decoration: const InputDecoration(labelText: 'Estoque Mínimo'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: locationController,
                decoration: const InputDecoration(labelText: 'Localização'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _createPart(
                nameController.text,
                descriptionController.text,
                int.tryParse(quantityController.text) ?? 0,
                int.tryParse(minStockController.text) ?? 10,
                locationController.text,
              );
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  Future<void> _createPart(String name, String description, int quantity, int minStock, String location) async {
    try {
      final result = await serviceLocator.partsService.createPart({
        'name': name,
        'description': description,
        'quantity': quantity,
        'minStock': minStock,
        'location': location,
        'categoryId': '1', // Default category
      });

      if (mounted) {
        if (result['success'] == true) {
          Fluttertoast.showToast(
            msg: 'Peça cadastrada com sucesso!',
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.TOP,
          );
          _loadParts();
        } else {
          Fluttertoast.showToast(
            msg: result['error'] ?? 'Erro ao cadastrar peça',
            toastLength: Toast.LENGTH_LONG,
            gravity: ToastGravity.TOP,
            backgroundColor: Colors.red,
          );
        }
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Erro: ${e.toString()}',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.TOP,
        backgroundColor: Colors.red,
      );
    }
  }

  void _showEditPartDialog(dynamic part) {
    final nameController = TextEditingController(text: part['name'] ?? '');
    final descriptionController = TextEditingController(text: part['description'] ?? '');
    final quantityController = TextEditingController(text: (part['quantity'] ?? 0).toString());
    final minStockController = TextEditingController(text: (part['minStock'] ?? 10).toString());
    final locationController = TextEditingController(text: part['location'] ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar Peça'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nome'),
              ),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Descrição'),
                maxLines: 2,
              ),
              TextField(
                controller: quantityController,
                decoration: const InputDecoration(labelText: 'Quantidade'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: minStockController,
                decoration: const InputDecoration(labelText: 'Estoque Mínimo'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: locationController,
                decoration: const InputDecoration(labelText: 'Localização'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _updatePart(
                part['id'],
                nameController.text,
                descriptionController.text,
                int.tryParse(quantityController.text) ?? 0,
                int.tryParse(minStockController.text) ?? 10,
                locationController.text,
              );
            },
            child: const Text('Atualizar'),
          ),
        ],
      ),
    );
  }

  Future<void> _updatePart(String id, String name, String description, int quantity, int minStock, String location) async {
    try {
      final result = await serviceLocator.partsService.updatePart(id, {
        'name': name,
        'description': description,
        'quantity': quantity,
        'minStock': minStock,
        'location': location,
      });

      if (mounted) {
        if (result['success'] == true) {
          Fluttertoast.showToast(
            msg: 'Peça atualizada com sucesso!',
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.TOP,
          );
          _loadParts();
        } else {
          Fluttertoast.showToast(
            msg: result['error'] ?? 'Erro ao atualizar peça',
            toastLength: Toast.LENGTH_LONG,
            gravity: ToastGravity.TOP,
            backgroundColor: Colors.red,
          );
        }
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Erro: ${e.toString()}',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.TOP,
        backgroundColor: Colors.red,
      );
    }
  }

  void _confirmDeletePart(String id, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir Peça'),
        content: Text('Tem certeza que deseja excluir a peça "$name"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context);
              await _deletePart(id, name);
            },
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }

  Future<void> _deletePart(String id, String name) async {
    try {
      final result = await serviceLocator.partsService.deletePart(id);

      if (mounted) {
        if (result['success'] == true) {
          Fluttertoast.showToast(
            msg: 'Peça excluída com sucesso!',
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.TOP,
          );
          _loadParts();
        } else {
          Fluttertoast.showToast(
            msg: result['error'] ?? 'Erro ao excluir peça',
            toastLength: Toast.LENGTH_LONG,
            gravity: ToastGravity.TOP,
            backgroundColor: Colors.red,
          );
        }
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Erro: ${e.toString()}',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.TOP,
        backgroundColor: Colors.red,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Peças e Materiais'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadParts,
            tooltip: 'Atualizar',
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearchDialog(),
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterDialog(),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _parts.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inventory_2_outlined, size: 64, color: AppColors.textHint),
                      const SizedBox(height: 16),
                      Text(
                        'Nenhuma peça cadastrada',
                        style: TextStyle(fontSize: 16, color: AppColors.textHint),
                      ),
                    ],
                  ),
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 900;
                    return GridView.builder(
                      padding: const EdgeInsets.all(18),
                      itemCount: _parts.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: isWide ? 3 : 1,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: isWide ? 3.7 : 4.6,
                      ),
                      itemBuilder: (context, index) {
                        final part = _parts[index];
                        final quantity = part['quantity'] as int? ?? 0;
                        final minStock = part['minStock'] as int? ?? 10;
                        final isCritical = quantity <= minStock;
                        final stockColor = isCritical ? AppColors.stockMinimo : AppColors.stockNormal;

                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isCritical ? AppColors.stockMinimo.withAlpha(60) : Colors.transparent,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(8),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withAlpha(28),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(Icons.inventory_2, color: AppColors.primary, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      part['name'] ?? 'Sem nome',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      part['categoryName'] ?? 'Sem categoria',
                                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                    ),
                                    if (part['location'] != null && part['location'].toString().isNotEmpty) ...[
                                      const SizedBox(height: 5),
                                      Row(
                                        children: [
                                          const Icon(Icons.location_on, size: 13, color: AppColors.textSecondary),
                                          const SizedBox(width: 3),
                                          Text(
                                            part['location'] ?? '',
                                            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '$quantity UN',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                      color: stockColor,
                                    ),
                                  ),
                                  if (isCritical) ...[
                                    const SizedBox(height: 5),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.stockMinimo.withAlpha(40),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Text(
                                        'Crítico',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: AppColors.stockMinimo,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'edit') {
                                    _showEditPartDialog(part);
                                  } else if (value == 'delete') {
                                    _confirmDeletePart(part['id'], part['name'] ?? '');
                                  }
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(value: 'edit', child: Text('Editar')),
                                  const PopupMenuItem(value: 'delete', child: Text('Excluir')),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddPartDialog,
        icon: const Icon(Icons.add),
        label: const Text('Nova Peça'),
      ),
    );
  }

  void _showSearchDialog() {
    final controller = TextEditingController(text: _searchQuery);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Buscar Peças'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Nome ou descrição',
            prefixIcon: Icon(Icons.search),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => _searchQuery = controller.text);
              _loadParts();
            },
            child: const Text('Buscar'),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filtros'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CheckboxListTile(
              title: const Text('Apenas estoque crítico'),
              value: _showCriticalOnly,
              onChanged: (value) {
                setState(() {
                  _showCriticalOnly = value ?? false;
                  if (_showCriticalOnly) _showMinimumOnly = false;
                });
              },
            ),
            CheckboxListTile(
              title: const Text('Apenas estoque mínimo'),
              value: _showMinimumOnly,
              onChanged: (value) {
                setState(() {
                  _showMinimumOnly = value ?? false;
                  if (_showMinimumOnly) _showCriticalOnly = false;
                });
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _showCriticalOnly = false;
                _showMinimumOnly = false;
                _searchQuery = '';
              });
              _loadParts();
            },
            child: const Text('Limpar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _loadParts();
            },
            child: const Text('Aplicar'),
          ),
        ],
      ),
    );
  }
}