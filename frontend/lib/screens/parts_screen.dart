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
  final String _selectedCategory = '';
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
    final maxStockController = TextEditingController(text: '100');
    final locationController = TextEditingController();
    final shelfController = TextEditingController();
    final supplierController = TextEditingController();
    String? selectedCategoryId = '1';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Nova Peça'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nome *',
                    prefixIcon: Icon(Icons.label),
                  ),
                ),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Descrição',
                    prefixIcon: Icon(Icons.description),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: quantityController,
                        decoration: const InputDecoration(
                          labelText: 'Quantidade *',
                          prefixIcon: Icon(Icons.inventory),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: minStockController,
                        decoration: const InputDecoration(
                          labelText: 'Est. Mínimo *',
                          prefixIcon: Icon(Icons.remove_circle_outline),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: maxStockController,
                  decoration: const InputDecoration(
                    labelText: 'Estoque Máximo',
                    prefixIcon: Icon(Icons.add_circle_outline),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: locationController,
                        decoration: const InputDecoration(
                          labelText: 'Localização',
                          prefixIcon: Icon(Icons.location_on),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: shelfController,
                        decoration: const InputDecoration(
                          labelText: 'Prateleira',
                          prefixIcon: Icon(Icons.shelves),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: supplierController,
                  decoration: const InputDecoration(
                    labelText: 'Fornecedor',
                    prefixIcon: Icon(Icons.business),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                Navigator.pop(context);
                await _createPart(
                  nameController.text,
                  descriptionController.text,
                  int.tryParse(quantityController.text) ?? 0,
                  int.tryParse(minStockController.text) ?? 10,
                  int.tryParse(maxStockController.text) ?? 100,
                  locationController.text,
                  shelfController.text,
                  supplierController.text,
                  selectedCategoryId,
                );
              },
              icon: const Icon(Icons.save),
              label: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _createPart(String name, String description, int quantity, int minStock, int maxStock, String location, String shelf, String supplier, String? categoryId) async {
    try {
      final result = await serviceLocator.partsService.createPart({
        'name': name,
        'description': description,
        'quantity': quantity,
        'minStock': minStock,
        'maxStock': maxStock,
        'location': location,
        'shelf': shelf,
        'supplier': supplier,
        'categoryId': categoryId,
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
    final maxStockController = TextEditingController(text: (part['maxStock'] ?? 100).toString());
    final locationController = TextEditingController(text: part['location'] ?? '');
    final shelfController = TextEditingController(text: part['shelf'] ?? '');
    final supplierController = TextEditingController(text: part['supplier'] ?? '');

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
                maxLines: 3,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: quantityController,
                      decoration: const InputDecoration(labelText: 'Quantidade'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: minStockController,
                      decoration: const InputDecoration(labelText: 'Est. Mínimo'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: maxStockController,
                decoration: const InputDecoration(labelText: 'Estoque Máximo'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: locationController,
                      decoration: const InputDecoration(labelText: 'Localização'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: shelfController,
                      decoration: const InputDecoration(labelText: 'Prateleira'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: supplierController,
                decoration: const InputDecoration(labelText: 'Fornecedor'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(context);
              await _updatePart(
                part['id'],
                nameController.text,
                descriptionController.text,
                int.tryParse(quantityController.text) ?? 0,
                int.tryParse(minStockController.text) ?? 10,
                int.tryParse(maxStockController.text) ?? 100,
                locationController.text,
                shelfController.text,
                supplierController.text,
              );
            },
            icon: const Icon(Icons.update),
            label: const Text('Atualizar'),
          ),
        ],
      ),
    );
  }

  Future<void> _updatePart(String id, String name, String description, int quantity, int minStock, int maxStock, String location, String shelf, String supplier) async {
    try {
      final result = await serviceLocator.partsService.updatePart(id, {
        'name': name,
        'description': description,
        'quantity': quantity,
        'minStock': minStock,
        'maxStock': maxStock,
        'location': location,
        'shelf': shelf,
        'supplier': supplier,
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
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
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
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inventory_2_outlined, size: 64, color: AppColors.textHint),
                      SizedBox(height: 16),
                      Text(
                        'Nenhuma peça cadastrada',
                        style: TextStyle(fontSize: 16, color: AppColors.textHint),
                      ),
                    ],
                  ),
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 1200;
                    final isMedium = constraints.maxWidth >= 800;
                    int crossAxisCount;
                    double childAspectRatio;
                    
                    if (isWide) {
                      crossAxisCount = 3;
                      childAspectRatio = 1.8;
                    } else if (isMedium) {
                      crossAxisCount = 2;
                      childAspectRatio = 1.5;
                    } else {
                      crossAxisCount = 1;
                      childAspectRatio = 2.2;
                    }
                    
                    return GridView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _parts.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: childAspectRatio,
                      ),
                      itemBuilder: (context, index) {
                        final part = _parts[index];
                        final quantity = part['quantity'] as int? ?? 0;
                        final minStock = part['minStock'] as int? ?? 10;
                        final maxStock = part['maxStock'] as int? ?? 100;
                        final isCritical = quantity <= minStock;
                        final isNearMinimum = quantity <= minStock * 1.5 && quantity > minStock;
                        final stockColor = isCritical ? AppColors.stockMinimo : (isNearMinimum ? Colors.orange : AppColors.stockNormal);
                        final stockPercentage = maxStock > 0 ? (quantity / maxStock * 100).clamp(0, 100) : 0.0;

                        return Card(
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: isCritical ? AppColors.stockMinimo.withAlpha(80) : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header com ícone e nome
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isCritical 
                                      ? AppColors.stockMinimo.withAlpha(20)
                                      : AppColors.primary.withAlpha(10),
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(12),
                                    topRight: Radius.circular(12),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: isCritical 
                                            ? AppColors.stockMinimo.withAlpha(40)
                                            : AppColors.primary.withAlpha(30),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        isCritical ? Icons.warning : Icons.inventory_2,
                                        color: isCritical ? AppColors.stockMinimo : AppColors.primary,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            part['name'] ?? 'Sem nome',
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textPrimary,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          if (part['categoryName'] != null)
                                            Text(
                                              part['categoryName'],
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: AppColors.textSecondary,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              
                              // Corpo do card
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Descrição
                                      if (part['description'] != null && part['description'].toString().isNotEmpty)
                                        Text(
                                          part['description'],
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.textSecondary,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      
                                      const SizedBox(height: 8),
                                      
                                      // Quantidade e status
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'Quantidade',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  color: AppColors.textHint,
                                                ),
                                              ),
                                              Text(
                                                '$quantity UN',
                                                style: TextStyle(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.w800,
                                                  color: stockColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                          if (isCritical)
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: AppColors.stockMinimo.withAlpha(30),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: const Text(
                                                'CRÍTICO',
                                                style: TextStyle(
                                                  fontSize: 9,
                                                  color: AppColors.stockMinimo,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            )
                                          else if (isNearMinimum)
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: Colors.orange.withAlpha(30),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: const Text(
                                                'ATENÇÃO',
                                                style: TextStyle(
                                                  fontSize: 9,
                                                  color: Colors.orange,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      
                                      const Spacer(),
                                      
                                      // Barra de progresso do estoque
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Estoque: ${stockPercentage.toStringAsFixed(0)}%',
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                  color: AppColors.textHint,
                                                ),
                                              ),
                                              Text(
                                                'Min: $minStock | Max: $maxStock',
                                                style: const TextStyle(
                                                  fontSize: 9,
                                                  color: AppColors.textHint,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(4),
                                            child: LinearProgressIndicator(
                                              value: stockPercentage / 100,
                                              backgroundColor: Colors.grey[200],
                                              valueColor: AlwaysStoppedAnimation<Color>(
                                                isCritical ? AppColors.stockMinimo : AppColors.primary,
                                              ),
                                              minHeight: 6,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              
                              // Footer com informações adicionais
                              if (part['location'] != null || part['shelf'] != null || part['supplier'] != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[50],
                                    borderRadius: const BorderRadius.only(
                                      bottomLeft: Radius.circular(12),
                                      bottomRight: Radius.circular(12),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (part['location'] != null && part['location'].toString().isNotEmpty)
                                        Row(
                                          children: [
                                            const Icon(Icons.location_on, size: 12, color: AppColors.textSecondary),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                part['location'],
                                                style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      if (part['shelf'] != null && part['shelf'].toString().isNotEmpty)
                                        Row(
                                          children: [
                                            const Icon(Icons.shelves, size: 12, color: AppColors.textSecondary),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Prateleira: ${part['shelf']}',
                                              style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                                            ),
                                          ],
                                        ),
                                      if (part['supplier'] != null && part['supplier'].toString().isNotEmpty)
                                        Row(
                                          children: [
                                            const Icon(Icons.business, size: 12, color: AppColors.textSecondary),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                part['supplier'],
                                                style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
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
}