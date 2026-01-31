import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../Menu/drawer.widget.dart';
import 'package:voyage/l10n/app_localizations.dart';

class GestionAssurancePage extends StatefulWidget {
  const GestionAssurancePage({Key? key}) : super(key: key);

  @override
  State<GestionAssurancePage> createState() => _GestionAssurancePageState();
}

class _GestionAssurancePageState extends State<GestionAssurancePage> {
  final TextEditingController _compagnieController = TextEditingController();
  final TextEditingController _numeroPoliceController = TextEditingController();
  final TextEditingController _dateDebutController = TextEditingController();
  final TextEditingController _dateFinController = TextEditingController();

  final List<dynamic> _assurances = [];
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
    await Future.wait([_loadAssurances(), _loadVehicules()]);
  }

  Future<void> _loadVehicules() async {
    try {
      final vehicules = await VoitureService.getVoitures();
      if (mounted) {
        setState(() => _vehicules = vehicules);
      }
    } catch (e) {
      // Silent fail - vehicles are optional
    }
  }

  @override
  void dispose() {
    _compagnieController.dispose();
    _numeroPoliceController.dispose();
    _dateDebutController.dispose();
    _dateFinController.dispose();
    super.dispose();
  }

  Future<void> _loadAssurances() async {
    setState(() => _isLoading = true);
    try {
      final data = await AssuranceService.getAssurances();
      if (mounted) {
        setState(() {
          _assurances.clear();
          _assurances.addAll(data);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _createAssurance(Map<String, dynamic> data) async {
    final validationError = _validateAssuranceData(data);
    if (validationError != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(validationError), backgroundColor: Colors.red),
        );
      }
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final response = await AssuranceService.createAssurance(data);
      if (response != null && mounted) {
        _loadAssurances();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Assurance ajoutée avec succès'),
            backgroundColor: Colors.green,
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erreur lors de la création'),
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

  Future<void> _updateAssurance(int id, Map<String, dynamic> data) async {
    final validationError = _validateAssuranceData(data);
    if (validationError != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(validationError), backgroundColor: Colors.red),
        );
      }
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final response = await AssuranceService.updateAssurance(id, data);
      if (response != null && mounted) {
        _loadAssurances();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Assurance modifiée avec succès'),
            backgroundColor: Colors.green,
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erreur lors de la mise à jour'),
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

  Future<void> _deleteAssurance(int id) async {
    // Confirmation avant suppression
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text(
          'Êtes-vous sûr de vouloir supprimer cette assurance ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final success = await AssuranceService.deleteAssurance(id);
      if (success && mounted) {
        _loadAssurances();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Assurance supprimée avec succès'),
            backgroundColor: Colors.green,
          ),
        );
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

  void _showAddEditDialog([Map<String, dynamic>? assurance]) {
    final isEdit = assurance != null;
    if (isEdit) {
      _compagnieController.text = assurance['compagnie']?.toString() ?? '';
      _numeroPoliceController.text =
          assurance['numero_police']?.toString() ?? '';
      _dateDebutController.text = assurance['date_debut']?.toString() ?? '';
      _dateFinController.text = assurance['date_fin']?.toString() ?? '';
      _selectedVehiculeId = assurance['vehicule_id'];
    } else {
      _compagnieController.clear();
      _numeroPoliceController.clear();
      _dateDebutController.clear();
      _dateFinController.clear();
      _selectedVehiculeId = null;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Container(
          height: MediaQuery.of(context).size.height * 0.7,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isEdit
                    ? AppLocalizations.of(context)!.editInsurance
                    : AppLocalizations.of(context)!.newInsurance,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildTextField(
                        _compagnieController,
                        AppLocalizations.of(context)!.insuranceCompany,
                        icon: Icons.business,
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        _numeroPoliceController,
                        AppLocalizations.of(context)!.policyNumber,
                        icon: Icons.description,
                      ),
                      const SizedBox(height: 12),
                      _buildVehiculeDropdown(),
                      const SizedBox(height: 12),
                      _buildDateField(
                        _dateDebutController,
                        AppLocalizations.of(context)!.startDate,
                        context,
                      ),
                      const SizedBox(height: 12),
                      _buildDateField(
                        _dateFinController,
                        AppLocalizations.of(context)!.endDate,
                        context,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  final data = {
                    "compagnie": _compagnieController.text.trim(),
                    "numero_police": _numeroPoliceController.text.trim(),
                    "date_debut": _dateDebutController.text.trim(),
                    "date_fin": _dateFinController.text.trim(),
                    "vehicule_id": _selectedVehiculeId,
                  };
                  Navigator.pop(context);
                  if (isEdit) {
                    _updateAssurance(assurance['id'], data);
                  } else {
                    _createAssurance(data);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromRGBO(4, 92, 165, 1),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  isEdit
                      ? AppLocalizations.of(context)!.edit
                      : AppLocalizations.of(context)!.add,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _validateAssuranceData(Map<String, dynamic> data) {
    final debut = data['date_debut']?.toString().trim();
    final fin = data['date_fin']?.toString().trim();
    if (debut == null || debut.isEmpty) return 'La date de début est requise';
    if (fin == null || fin.isEmpty) return 'La date de fin est requise';
    DateTime? d1;
    DateTime? d2;
    try {
      d1 = DateTime.parse(debut);
      d2 = DateTime.parse(fin);
    } catch (_) {
      return 'Format de date invalide (YYYY-MM-DD)';
    }
    if (d2.isBefore(d1)) {
      return 'La date de fin doit être après la date de début';
    }
    return null;
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    IconData? icon,
    TextInputType keyboard = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: icon != null ? Icon(icon) : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey.withOpacity(0.1),
      ),
    );
  }

  Widget _buildDateField(
    TextEditingController controller,
    String label,
    BuildContext context,
  ) {
    return InkWell(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (date != null) {
          setState(() {
            controller.text = date.toIso8601String().split('T')[0];
          });
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.calendar_today),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.grey.withOpacity(0.1),
        ),
        child: Text(
          controller.text.isEmpty ? 'Sélectionner une date' : controller.text,
          style: TextStyle(
            color: controller.text.isEmpty ? Colors.grey : Colors.black,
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
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey.withOpacity(0.1),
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

  @override
  Widget build(BuildContext context) {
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
                        AppLocalizations.of(context)!.insuranceManagement,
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
                      onPressed: () => _showAddEditDialog(),
                    ),
                  ],
                ),
              ),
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
                      : _assurances.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.security,
                                size: 80,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                AppLocalizations.of(context)!.noInsurances,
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
                          itemCount: _assurances.length,
                          itemBuilder: (context, index) {
                            final assurance = _assurances[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 16),
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(16),
                                leading: CircleAvatar(
                                  backgroundColor: Colors.blue.withOpacity(0.1),
                                  child: const Icon(
                                    Icons.security,
                                    color: Colors.blue,
                                  ),
                                ),
                                title: Text(
                                  assurance['compagnie']?.toString() ??
                                      AppLocalizations.of(
                                        context,
                                      )!.unknownCompany,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text(
                                      '${AppLocalizations.of(context)!.policy}: ${assurance['numero_police']?.toString() ?? ''}',
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _formatVehicule(assurance['vehicule']),
                                      style: TextStyle(
                                        color: Colors.grey[800],
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${assurance['date_debut']?.toString() ?? ''} - ${assurance['date_fin']?.toString() ?? ''}',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.edit,
                                        color: Colors.orange,
                                      ),
                                      onPressed: () =>
                                          _showAddEditDialog(assurance),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      onPressed: () =>
                                          _deleteAssurance(assurance['id']),
                                    ),
                                  ],
                                ),
                              ),
                            );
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
}
