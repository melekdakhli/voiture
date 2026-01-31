import 'package:flutter/material.dart';
import '../Menu/drawer.widget.dart';
import '../services/api_service.dart';
import 'package:voyage/l10n/app_localizations.dart';

class SuiviKilometragePage extends StatefulWidget {
  const SuiviKilometragePage({Key? key}) : super(key: key);

  @override
  State<SuiviKilometragePage> createState() => _SuiviKilometragePageState();
}

class _SuiviKilometragePageState extends State<SuiviKilometragePage> {
  final TextEditingController _kilometrageController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  DateTime? _selectedDate;
  int? _selectedVehiculeId;

  List<dynamic> _vehicules = [];
  List<dynamic> _suivis = [];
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
      final suivis = await KilometrageService.getKilometrages();
      if (!mounted) return;
      setState(() {
        _vehicules = vehicules;
        _suivis = suivis;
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
    final totalKm = _suivis.isNotEmpty
        ? _suivis.fold<int>(
            0,
            (sum, item) =>
                sum +
                (int.tryParse(item['kilometrage_actuel'].toString()) ?? 0),
          )
        : 0;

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
              _buildStats(totalKm),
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
                      : _suivis.isEmpty
                      ? _buildEmpty()
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _suivis.length,
                          itemBuilder: (context, index) =>
                              _buildSuiviCard(_suivis[index]),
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
              AppLocalizations.of(context)!.mileageTrackingTitle,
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

  Widget _buildStats(int totalKm) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              AppLocalizations.of(context)!.records,
              '${_suivis.length}',
              Icons.article,
              Colors.red,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              AppLocalizations.of(context)!.totalKm,
              '$totalKm',
              Icons.speed,
              Colors.blue,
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
              fontSize: 20,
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
          Icon(Icons.speed_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Aucun suivi enregistré',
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

  Widget _buildSuiviCard(Map<String, dynamic> suivi) {
    final vehicule = suivi['vehicule'];
    final dateStr = suivi['date_enregistrement']?.toString() ?? '';
    final km = suivi['kilometrage_actuel']?.toString() ?? '0';
    final notes = suivi['notes']?.toString() ?? '';
    final vehiculeName = _formatVehiculeName(vehicule);
    final formattedDate = _formatDate(dateStr);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.red.withOpacity(0.3), width: 1),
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
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.speed, color: Colors.red),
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
                      formattedDate,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$km KM',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (notes.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(notes, style: TextStyle(color: Colors.grey[700])),
          ],
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                onPressed: () => _showAddEditBottomSheet(existing: suivi),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: () => _deleteSuivi(suivi['id']),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAddEditBottomSheet({Map<String, dynamic>? existing}) {
    _selectedVehiculeId = existing?['vehicule_id'];
    _kilometrageController.text =
        existing?['kilometrage_actuel']?.toString() ?? '';
    _notesController.text = existing?['notes']?.toString() ?? '';
    _selectedDate = existing != null && existing['date_enregistrement'] != null
        ? DateTime.tryParse(existing['date_enregistrement'])
        : DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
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
                    ? AppLocalizations.of(context)!.newMileageRecord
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
              _buildNumberField(
                controller: _kilometrageController,
                label: AppLocalizations.of(context)!.mileage,
                icon: Icons.speed,
              ),
              const SizedBox(height: 12),
              _buildNotesField(),
              const SizedBox(height: 12),
              _buildDateField(),
              const Spacer(),
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _isSubmitting
                      ? null
                      : () => _submitSuivi(existing?['id']),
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
          hint: Text(AppLocalizations.of(context)!.selectDate),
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

  Widget _buildNotesField() {
    return TextField(
      controller: _notesController,
      maxLines: 2,
      decoration: InputDecoration(
        labelText: 'Notes (optionnel)',
        prefixIcon: const Icon(Icons.notes),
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

  Future<void> _submitSuivi(int? id) async {
    if (_selectedVehiculeId == null ||
        _kilometrageController.text.trim().isEmpty ||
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

    final km = int.tryParse(_kilometrageController.text.trim());
    if (km == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kilométrage invalide'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    final payload = {
      'vehicule_id': _selectedVehiculeId,
      'kilometrage_actuel': km,
      'date_enregistrement': _selectedDate!.toIso8601String().split('T').first,
      'notes': _notesController.text.trim(),
    };

    setState(() => _isSubmitting = true);
    Navigator.pop(context);

    try {
      Map<String, dynamic>? result;
      if (id == null) {
        result = await KilometrageService.createKilometrage(payload);
      } else {
        result = await KilometrageService.updateKilometrage(id, payload);
      }

      if (result != null) {
        _loadData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                id == null ? 'Kilométrage ajouté' : 'Kilométrage mis à jour',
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

  Future<void> _deleteSuivi(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Supprimer cet enregistrement ?'),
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
      final success = await KilometrageService.deleteKilometrage(id);
      if (success) {
        _loadData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Enregistrement supprimé'),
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
    _kilometrageController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}
