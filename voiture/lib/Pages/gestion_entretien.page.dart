import 'package:flutter/material.dart';
import '../Menu/drawer.widget.dart';
import '../services/api_service.dart';
import 'package:voyage/l10n/app_localizations.dart';

class GestionEntretienPage extends StatefulWidget {
  const GestionEntretienPage({Key? key}) : super(key: key);

  @override
  State<GestionEntretienPage> createState() => _GestionEntretienPageState();
}

class _GestionEntretienPageState extends State<GestionEntretienPage> {
  final TextEditingController _typeController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _coutController = TextEditingController();
  DateTime? _selectedDate;
  String _statut = 'Planifié';
  int? _selectedVehiculeId;

  List<dynamic> _vehicules = [];
  List<dynamic> _entretiens = [];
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
      final entretiens = await EntretienService.getEntretiens();
      if (!mounted) return;
      setState(() {
        _vehicules = vehicules;
        _entretiens = entretiens;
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
    final totalCout = _entretiens.fold<double>(
      0,
      (sum, item) => sum + (double.tryParse(item['cout'].toString()) ?? 0),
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
              _buildHeader(),
              _buildStats(totalCout),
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
                      : _entretiens.isEmpty
                      ? _buildEmpty()
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _entretiens.length,
                          itemBuilder: (context, index) =>
                              _buildEntretienCard(_entretiens[index]),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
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
              AppLocalizations.of(context)!.maintenanceManagementTitle,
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

  Widget _buildStats(double totalCout) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              AppLocalizations.of(context)!.maintenances,
              '${_entretiens.length}',
              Icons.build,
              Colors.purple,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              AppLocalizations.of(context)!.totalCost,
              '${totalCout.toStringAsFixed(2)} DA',
              Icons.attach_money,
              Colors.red,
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

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.build_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Aucun entretien enregistré',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  String _formatVehiculeName(dynamic vehicule) {
    if (vehicule == null) return 'Véhicule';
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

  Widget _buildEntretienCard(Map<String, dynamic> entretien) {
    Color statusColor;
    switch (entretien['statut']) {
      case 'Terminé':
        statusColor = Colors.green;
        break;
      case 'En cours':
        statusColor = Colors.orange;
        break;
      default:
        statusColor = Colors.blue;
    }

    final vehicule = entretien['vehicule'];
    final type = entretien['type_entretien'] ?? '';
    final desc = entretien['description'] ?? '';
    final cout = entretien['cout']?.toString() ?? '0';
    final dateStr = entretien['date_entretien']?.toString() ?? '';
    final statut = entretien['statut'] ?? '';
    final formattedDate = _formatDate(dateStr);
    final vehiculeName = _formatVehiculeName(vehicule);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: statusColor.withOpacity(0.3), width: 1),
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
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.build, color: statusColor, size: 24),
              ),
              const SizedBox(width: 12),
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
                      type,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statut,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          if (desc.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(desc, style: TextStyle(fontSize: 14, color: Colors.grey[700])),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Text(
                formattedDate,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              const Spacer(),
              Text(
                '$cout DA',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.purple,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                onPressed: () => _showAddEditBottomSheet(existing: entretien),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: () => _deleteEntretien(entretien['id']),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAddEditBottomSheet({Map<String, dynamic>? existing}) {
    _selectedVehiculeId = existing?['vehicule_id'];
    _typeController.text = existing?['type_entretien']?.toString() ?? '';
    _descriptionController.text = existing?['description']?.toString() ?? '';
    _coutController.text = existing?['cout']?.toString() ?? '';
    _statut = existing?['statut'] ?? 'Planifié';
    _selectedDate = existing != null && existing['date_entretien'] != null
        ? DateTime.tryParse(existing['date_entretien'])
        : DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Container(
          height: MediaQuery.of(context).size.height * 0.85,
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
                      ? AppLocalizations.of(context)!.newMaintenance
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
                _buildTextField(
                  controller: _typeController,
                  label: AppLocalizations.of(context)!.maintenanceType,
                  icon: Icons.build_outlined,
                  hint: AppLocalizations.of(context)!.maintenanceExample,
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _descriptionController,
                  label: AppLocalizations.of(context)!.description,
                  icon: Icons.description_outlined,
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                _buildNumberField(
                  controller: _coutController,
                  label: AppLocalizations.of(context)!.cost,
                  icon: Icons.attach_money,
                ),
                const SizedBox(height: 12),
                _buildStatusSelector(),
                const SizedBox(height: 12),
                _buildDateField(),
                const Spacer(),
                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isSubmitting
                        ? null
                        : () => _submitEntretien(existing?['id']),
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    String? hint,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        filled: true,
        fillColor: Colors.grey.withOpacity(0.05),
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

  Widget _buildStatusSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.status,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildStatusButton(
                'Planifié',
                AppLocalizations.of(context)!.planned,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildStatusButton(
                'En cours',
                AppLocalizations.of(context)!.inProgress,
                Colors.orange,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildStatusButton(
                'Terminé',
                AppLocalizations.of(context)!.completed,
                Colors.green,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusButton(String status, String label, Color color) {
    final isSelected = _statut == status;
    return InkWell(
      onTap: () => setState(() => _statut = status),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withOpacity(0.1)
              : Colors.grey.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : Colors.grey.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? color : Colors.grey,
          ),
        ),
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
          lastDate: DateTime(2100),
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

  Future<void> _submitEntretien(int? id) async {
    if (_selectedVehiculeId == null ||
        _typeController.text.trim().isEmpty ||
        _coutController.text.trim().isEmpty ||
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

    final cout = double.tryParse(_coutController.text.trim());
    if (cout == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Coût invalide'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    final payload = {
      'vehicule_id': _selectedVehiculeId,
      'type_entretien': _typeController.text.trim(),
      'description': _descriptionController.text.trim(),
      'cout': cout,
      'statut': _statut,
      'date_entretien': _selectedDate!.toIso8601String().split('T').first,
    };

    setState(() => _isSubmitting = true);
    Navigator.pop(context);

    try {
      Map<String, dynamic>? result;
      if (id == null) {
        result = await EntretienService.createEntretien(payload);
      } else {
        result = await EntretienService.updateEntretien(id, payload);
      }

      if (result != null) {
        _loadData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                id == null
                    ? 'Entretien ajouté avec succès'
                    : 'Entretien mis à jour avec succès',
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

  Future<void> _deleteEntretien(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Supprimer cet entretien ?'),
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
      final success = await EntretienService.deleteEntretien(id);
      if (success) {
        _loadData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Entretien supprimé'),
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
    _typeController.dispose();
    _descriptionController.dispose();
    _coutController.dispose();
    super.dispose();
  }
}
