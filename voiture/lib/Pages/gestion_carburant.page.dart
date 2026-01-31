import 'package:flutter/material.dart';
import '../Menu/drawer.widget.dart';
import '../services/api_service.dart';
import 'package:voyage/l10n/app_localizations.dart';

class GestionCarburantPage extends StatefulWidget {
  const GestionCarburantPage({Key? key}) : super(key: key);

  @override
  State<GestionCarburantPage> createState() => _GestionCarburantPageState();
}

class _GestionCarburantPageState extends State<GestionCarburantPage> {
  final TextEditingController _litresController = TextEditingController();
  final TextEditingController _prixController = TextEditingController();
  DateTime? _selectedDate;
  String _typeCarburant = 'Essence';

  int? _selectedVehiculeId;
  List<dynamic> _vehicules = [];
  List<dynamic> _recharges = [];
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
      final vehicules = await VoitureService.getVoitures();
      final carburants = await CarburantService.getCarburants();
      if (!mounted) return;
      setState(() {
        _vehicules = vehicules;
        _recharges = carburants;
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
    final totalDepense = _recharges.fold<double>(
      0,
      (sum, item) =>
          sum + (double.tryParse(item['prix_total'].toString()) ?? 0),
    );
    final totalLitres = _recharges.fold<double>(
      0,
      (sum, item) =>
          sum + (double.tryParse(item['quantite_litres'].toString()) ?? 0),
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
              _buildHeader(context),
              _buildStats(context, totalLitres, totalDepense),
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
                      : _recharges.isEmpty
                      ? _buildEmpty(context)
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _recharges.length,
                          itemBuilder: (context, index) {
                            return _buildRechargeCard(_recharges[index]);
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

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.fuelManagementTitle,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Colors.white),
            onPressed: () => _showAddEditBottomSheet(),
          ),
        ],
      ),
    );
  }

  Widget _buildStats(
    BuildContext context,
    double totalLitres,
    double totalDepense,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              AppLocalizations.of(context)!.totalLitres,
              '${totalLitres.toStringAsFixed(1)} L',
              Icons.local_gas_station,
              Colors.orange,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              AppLocalizations.of(context)!.totalFuelCost,
              '${totalDepense.toStringAsFixed(2)} DA',
              Icons.attach_money,
              Colors.green,
            ),
          ),
        ],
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
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.local_gas_station_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.noRefuels,
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  String _formatVehiculeName(dynamic vehicule) {
    if (vehicule == null) return AppLocalizations.of(context)!.vehicle;
    if (vehicule is Map<String, dynamic>) {
      final marque = vehicule['marque']?.toString() ?? '';
      final modele = vehicule['modele']?.toString() ?? '';
      final immatriculation = vehicule['immatriculation']?.toString() ?? '';
      if (marque.isNotEmpty && modele.isNotEmpty) {
        return '$marque $modele${immatriculation.isNotEmpty ? ' ($immatriculation)' : ''}';
      }
      if (immatriculation.isNotEmpty) return immatriculation;
    }
    return vehicule.toString();
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    try {
      final date = DateTime.tryParse(dateStr);
      if (date != null) {
        return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
      }
    } catch (e) {
      // Ignore parsing errors
    }
    return dateStr;
  }

  Widget _buildRechargeCard(Map<String, dynamic> recharge) {
    final vehicule = recharge['vehicule'];
    final dateStr = recharge['date_recharge']?.toString() ?? '';
    final litres = recharge['quantite_litres']?.toString() ?? '0';
    final prix = recharge['prix_total']?.toString() ?? '0';
    final type = recharge['type_carburant'] ?? '';
    final vehiculeName = _formatVehiculeName(vehicule);
    final formattedDate = _formatDate(dateStr);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.orange.withOpacity(0.3), width: 1),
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
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.local_gas_station,
                  color: Colors.orange,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehiculeName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$litres L - $type',
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formattedDate,
                      style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$prix DA',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                  if ((double.tryParse(litres) ?? 0) > 0)
                    Text(
                      '${(double.tryParse(prix) ?? 0) / (double.tryParse(litres) ?? 1)} DA/L',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                onPressed: () => _showAddEditBottomSheet(existing: recharge),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: () => _deleteRecharge(recharge['id']),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAddEditBottomSheet({Map<String, dynamic>? existing}) {
    _selectedVehiculeId = existing?['vehicule_id'];
    _typeCarburant = existing?['type_carburant'] ?? 'Essence';
    _litresController.text = existing?['quantite_litres']?.toString() ?? '';
    _prixController.text = existing?['prix_total']?.toString() ?? '';
    _selectedDate = existing != null && existing['date_recharge'] != null
        ? DateTime.tryParse(existing['date_recharge'])
        : DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.80,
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
                    ? AppLocalizations.of(context)!.newRefuel
                    : AppLocalizations.of(context)!.edit,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              _buildVehiculeDropdown(),
              const SizedBox(height: 12),
              _buildFuelTypeSelector(),
              const SizedBox(height: 12),
              _buildNumberField(
                controller: _litresController,
                label: AppLocalizations.of(context)!.quantity,
                icon: Icons.water_drop_outlined,
              ),
              const SizedBox(height: 12),
              _buildNumberField(
                controller: _prixController,
                label: AppLocalizations.of(context)!.totalPrice,
                icon: Icons.attach_money,
              ),
              const SizedBox(height: 12),
              _buildDateField(),
              const Spacer(),
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _isSubmitting
                      ? null
                      : () => _submitRecharge(existing?['id']),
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

  Widget _buildFuelTypeSelector() {
    return Row(
      children: [
        Expanded(
          child: _buildFuelTypeButton(
            'Essence',
            AppLocalizations.of(context)!.gasoline,
            Icons.local_gas_station,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildFuelTypeButton(
            'Diesel',
            AppLocalizations.of(context)!.diesel,
            Icons.local_gas_station,
          ),
        ),
      ],
    );
  }

  Widget _buildFuelTypeButton(String type, String label, IconData icon) {
    final isSelected = _typeCarburant == type;
    return InkWell(
      onTap: () => setState(() => _typeCarburant = type),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.orange.withOpacity(0.1)
              : Colors.grey.withOpacity(0.05),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? Colors.orange : Colors.grey.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? Colors.orange : Colors.grey),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Colors.orange : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNumberField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        filled: true,
        fillColor: Colors.grey.withOpacity(0.05),
      ),
    );
  }

  Widget _buildDateField() {
    return InkWell(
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
                color: _selectedDate != null ? Colors.black : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitRecharge(int? id) async {
    if (_selectedVehiculeId == null ||
        _litresController.text.trim().isEmpty ||
        _prixController.text.trim().isEmpty ||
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

    final litres = double.tryParse(_litresController.text.trim());
    final prix = double.tryParse(_prixController.text.trim());
    if (litres == null || prix == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Valeurs numériques invalides'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    final payload = {
      'vehicule_id': _selectedVehiculeId,
      'type_carburant': _typeCarburant,
      'quantite_litres': litres,
      'prix_total': prix,
      'date_recharge': _selectedDate!.toIso8601String().split('T').first,
    };

    setState(() => _isSubmitting = true);
    Navigator.pop(context);

    try {
      Map<String, dynamic>? result;
      if (id == null) {
        result = await CarburantService.createCarburant(payload);
      } else {
        result = await CarburantService.updateCarburant(id, payload);
      }

      if (result != null) {
        _loadData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                id == null
                    ? 'Recharge ajoutée avec succès'
                    : 'Recharge mise à jour avec succès',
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
        String errorMessage = 'Erreur lors de l\'enregistrement';
        if (e.toString().isNotEmpty && e.toString() != 'null') {
          errorMessage = e.toString();
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _deleteRecharge(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Supprimer cette recharge ?'),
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
      final success = await CarburantService.deleteCarburant(id);
      if (success) {
        _loadData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Recharge supprimée'),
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
    _litresController.dispose();
    _prixController.dispose();
    super.dispose();
  }
}
