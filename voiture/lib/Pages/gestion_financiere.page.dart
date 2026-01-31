import 'package:flutter/material.dart';
import '../Menu/drawer.widget.dart';
import '../services/api_service.dart';
import 'package:voyage/l10n/app_localizations.dart';

class GestionFinancierePage extends StatefulWidget {
  const GestionFinancierePage({Key? key}) : super(key: key);

  @override
  State<GestionFinancierePage> createState() => _GestionFinancierePageState();
}

class _GestionFinancierePageState extends State<GestionFinancierePage> {
  final TextEditingController _montantController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _categorieController = TextEditingController();
  DateTime? _selectedDate;
  String _typeTransaction = 'Dépense';

  final List<Map<String, dynamic>> _transactions = [];
  List<dynamic> _vehicules = [];
  int? _selectedVehiculeId;
  bool _isLoading = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final txs = await TransactionService.getTransactions();
      final cars = await VoitureService.getVoitures();
      if (!mounted) return;
      setState(() {
        _transactions
          ..clear()
          ..addAll(txs.map((e) => e as Map<String, dynamic>));
        _vehicules = cars;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur de chargement: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalIncomes = _transactions.fold<double>(
      0,
      (sum, t) =>
          sum +
          ((t['type_transaction'] == 'Revenu')
              ? (double.tryParse(t['montant'].toString()) ?? 0)
              : 0),
    );
    final totalExpenses = _transactions.fold<double>(
      0,
      (sum, t) =>
          sum +
          ((t['type_transaction'] == 'Dépense')
              ? (double.tryParse(t['montant'].toString()) ?? 0)
              : 0),
    );

    return Scaffold(
      drawer: Mydrawer(),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color.fromRGBO(4, 92, 165, 1),
              const Color.fromRGBO(3, 155, 229, 1),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // App Bar
              Container(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context)!.financialManagementTitle,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.add_circle_outline,
                        color: Colors.white,
                      ),
                      onPressed: () => _showAddTransactionDialog(),
                    ),
                  ],
                ),
              ),
              // Stats Cards
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        AppLocalizations.of(context)!.incomes,
                        '${totalIncomes.toStringAsFixed(2)} DA',
                        Icons.trending_up,
                        Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        AppLocalizations.of(context)!.expenses,
                        '${totalExpenses.toStringAsFixed(2)} DA',
                        Icons.trending_down,
                        Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
              // Transactions List
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _transactions.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.account_balance_wallet_outlined,
                                size: 80,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Aucune transaction',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _transactions.length,
                          itemBuilder: (context, index) {
                            final transaction = _transactions[index];
                            return _buildTransactionCard(transaction);
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              Icon(icon, color: color, size: 24),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  String _formatVehicule(dynamic vehicule) {
    if (vehicule == null) return '';
    if (vehicule is Map<String, dynamic>) {
      final marque = vehicule['marque'] ?? '';
      final modele = vehicule['modele'] ?? '';
      final immat = vehicule['immatriculation'] ?? '';
      return '$marque $modele ($immat)'.trim();
    }
    return vehicule.toString();
  }

  Widget _buildTransactionCard(Map<String, dynamic> transaction) {
    final isIncome = transaction['type_transaction'] == 'Revenu';
    final montant = transaction['montant']?.toString() ?? '0';
    final desc = transaction['description']?.toString() ?? '';
    final cat = transaction['categorie']?.toString() ?? '';
    final date = transaction['date_transaction']?.toString() ?? '';
    final vehicule = transaction['vehicule'] ?? transaction['vehicule_id'];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isIncome
              ? Colors.green.withOpacity(0.3)
              : Colors.red.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (isIncome ? Colors.green : Colors.red).withOpacity(
                    0.1,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isIncome ? Icons.arrow_upward : Icons.arrow_downward,
                  color: isIncome ? Colors.green : Colors.red,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      desc,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (vehicule != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        _formatVehicule(vehicule),
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      cat,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      date,
                      style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
              Text(
                '${isIncome ? '+' : '-'}$montant DA',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isIncome ? Colors.green : Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                onPressed: () =>
                    _showAddTransactionDialog(existing: transaction),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: () => _deleteTransaction(transaction['id'] as int),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAddTransactionDialog({Map<String, dynamic>? existing}) {
    _montantController.text = existing?['montant']?.toString() ?? '';
    _descriptionController.text = existing?['description']?.toString() ?? '';
    _categorieController.text = existing?['categorie']?.toString() ?? '';
    _typeTransaction = existing?['type_transaction'] ?? 'Dépense';
    _selectedVehiculeId = existing?['vehicule_id'];
    _selectedDate = existing != null && existing['date_transaction'] != null
        ? DateTime.tryParse(existing['date_transaction'])
        : DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                existing == null
                    ? AppLocalizations.of(context)!.newTransaction
                    : AppLocalizations.of(context)!.edit,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              // Type Selector
              Row(
                children: [
                  Expanded(
                    child: _buildTypeButton(
                      'Revenu',
                      AppLocalizations.of(context)!.income,
                      Icons.trending_up,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTypeButton(
                      'Dépense',
                      AppLocalizations.of(context)!.expense,
                      Icons.trending_down,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Véhicule
              _buildVehiculeDropdown(),
              const SizedBox(height: 16),
              // Montant
              TextField(
                controller: _montantController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.amount,
                  prefixIcon: const Icon(Icons.monetization_on_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  filled: true,
                  fillColor: Colors.grey.withOpacity(0.05),
                ),
              ),
              const SizedBox(height: 16),
              // Description
              TextField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.description,
                  prefixIcon: const Icon(Icons.description_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  filled: true,
                  fillColor: Colors.grey.withOpacity(0.05),
                ),
              ),
              const SizedBox(height: 16),
              // Catégorie
              TextField(
                controller: _categorieController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.category,
                  prefixIcon: const Icon(Icons.category_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  filled: true,
                  fillColor: Colors.grey.withOpacity(0.05),
                ),
              ),
              const SizedBox(height: 16),
              // Date
              InkWell(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate ?? DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    setState(() => _selectedDate = date);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.withOpacity(0.3)),
                    borderRadius: BorderRadius.circular(15),
                    color: Colors.grey.withOpacity(0.05),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined),
                      const SizedBox(width: 16),
                      Text(
                        _selectedDate != null
                            ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                            : AppLocalizations.of(context)!.selectDate,
                        style: TextStyle(
                          color: _selectedDate != null
                              ? Colors.black
                              : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              // Save Button
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _isSubmitting
                      ? null
                      : () => _submitTransaction(existing?['id'] as int?),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromRGBO(4, 92, 165, 1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: _isSubmitting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          existing == null
                              ? AppLocalizations.of(context)!.add
                              : AppLocalizations.of(context)!.edit,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVehiculeDropdown() {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: AppLocalizations.of(context)!.vehicle,
        prefixIcon: const Icon(Icons.directions_car),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        filled: true,
        fillColor: Colors.grey.withOpacity(0.05),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: _selectedVehiculeId,
          isExpanded: true,
          hint: Text(AppLocalizations.of(context)!.vehicle),
          items: _vehicules
              .map(
                (v) => DropdownMenuItem<int>(
                  value: v['id'] as int,
                  child: Text(
                    '${v['marque']} ${v['modele']} (${v['immatriculation']})',
                  ),
                ),
              )
              .toList(),
          onChanged: (val) => setState(() => _selectedVehiculeId = val),
        ),
      ),
    );
  }

  Widget _buildTypeButton(String type, String label, IconData icon) {
    final isSelected = _typeTransaction == type;
    final color = type == 'Revenu' ? Colors.green : Colors.red;
    return InkWell(
      onTap: () => setState(() => _typeTransaction = type),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withOpacity(0.1)
              : Colors.grey.withOpacity(0.05),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? color : Colors.grey.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? color : Colors.grey),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? color : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitTransaction(int? id) async {
    if (_montantController.text.trim().isEmpty ||
        _descriptionController.text.trim().isEmpty ||
        _selectedDate == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.fillAllFields),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    final montant = double.tryParse(_montantController.text.trim());
    if (montant == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Montant invalide'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    final payload = {
      'montant': montant,
      'description': _descriptionController.text.trim(),
      'categorie': _categorieController.text.trim().isEmpty
          ? AppLocalizations.of(context)!.uncategorized
          : _categorieController.text.trim(),
      'type_transaction': _typeTransaction,
      'date_transaction': _selectedDate!.toIso8601String().split('T').first,
      'vehicule_id': _selectedVehiculeId,
    };

    setState(() => _isSubmitting = true);
    Navigator.pop(context);

    try {
      Map<String, dynamic>? result;
      if (id == null) {
        result = await TransactionService.createTransaction(payload);
      } else {
        result = await TransactionService.updateTransaction(id, payload);
      }

      if (result != null) {
        await _loadData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                id == null
                    ? 'Transaction ajoutée avec succès'
                    : 'Transaction mise à jour avec succès',
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erreur lors de l\'enregistrement'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _deleteTransaction(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.confirmDelete),
        content: const Text('Supprimer cette transaction ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              AppLocalizations.of(context)!.delete,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final success = await TransactionService.deleteTransaction(id);
      if (success) {
        await _loadData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Transaction supprimée'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erreur lors de la suppression'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _montantController.dispose();
    _descriptionController.dispose();
    _categorieController.dispose();
    super.dispose();
  }
}
