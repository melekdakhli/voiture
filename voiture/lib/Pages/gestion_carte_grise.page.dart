import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../Menu/drawer.widget.dart';
import 'package:voyage/l10n/app_localizations.dart';

class GestionCarteGrisePage extends StatefulWidget {
  const GestionCarteGrisePage({Key? key}) : super(key: key);

  @override
  State<GestionCarteGrisePage> createState() => _GestionCarteGrisePageState();
}

class _GestionCarteGrisePageState extends State<GestionCarteGrisePage> {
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

  // ------------------------ CONTROLLERS -------------------------
  final TextEditingController _numeroSerieController = TextEditingController();
  final TextEditingController _proprietaireController = TextEditingController();
  final TextEditingController _adresseController = TextEditingController();
  final TextEditingController _puissanceFiscaleController =
      TextEditingController();
  final TextEditingController _dateEmissionController = TextEditingController();
  final TextEditingController _dateExpirationController =
      TextEditingController();

  final List<dynamic> _cartes = [];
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
    await Future.wait([_loadCartes(), _loadVehicules()]);
  }

  Future<void> _loadVehicules() async {
    try {
      final vehicules = await VoitureService.getVoitures();
      if (mounted) {
        setState(() => _vehicules = vehicules);
      }
    } catch (e) {
      // Silent fail
    }
  }

  @override
  void dispose() {
    _numeroSerieController.dispose();
    _proprietaireController.dispose();
    _adresseController.dispose();
    _puissanceFiscaleController.dispose();
    _dateEmissionController.dispose();
    _dateExpirationController.dispose();
    super.dispose();
  }

  // ------------------------ LOAD LIST -------------------------
  Future<void> _loadCartes() async {
    setState(() => _isLoading = true);
    try {
      final list = await CarteGriseService.getCartes();
      if (mounted) {
        setState(() {
          _cartes.clear();
          _cartes.addAll(list);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erreur lors du chargement : $e"),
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

  // ------------------------ CRUD -------------------------

  Future<void> _create() async {
    final validationError = _validateForm();
    if (validationError != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(validationError), backgroundColor: Colors.red),
        );
      }
      return;
    }

    setState(() => _isSubmitting = true);

    final data = {
      "numero_serie": _numeroSerieController.text.trim(),
      "proprietaire": _proprietaireController.text.trim(),
      "adresse": _adresseController.text.trim(),
      "puissance_fiscale": _puissanceFiscaleController.text.trim(),
      "date_emission": _dateEmissionController.text.trim(),
      "date_expiration": _dateExpirationController.text.trim(),
      "vehicule_id": _selectedVehiculeId,
    };

    Navigator.pop(context);

    try {
      setState(() => _isLoading = true);
      final result = await CarteGriseService.createCarte(data);

      if (mounted) {
        setState(() => _isLoading = false);

        if (result != null) {
          _loadCartes();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Carte grise ajoutée avec succès"),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Erreur lors de la création"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur : $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _update(int id) async {
    final validationError = _validateForm();
    if (validationError != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(validationError), backgroundColor: Colors.red),
        );
      }
      return;
    }

    setState(() => _isSubmitting = true);

    final data = {
      "numero_serie": _numeroSerieController.text.trim(),
      "proprietaire": _proprietaireController.text.trim(),
      "adresse": _adresseController.text.trim(),
      "puissance_fiscale": _puissanceFiscaleController.text.trim(),
      "date_emission": _dateEmissionController.text.trim(),
      "date_expiration": _dateExpirationController.text.trim(),
      "vehicule_id": _selectedVehiculeId,
    };

    Navigator.pop(context);

    try {
      setState(() => _isLoading = true);
      final result = await CarteGriseService.updateCarte(id, data);

      if (mounted) {
        setState(() => _isLoading = false);

        if (result != null) {
          _loadCartes();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Carte grise modifiée avec succès"),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Erreur lors de la modification"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur : $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _delete(int id) async {
    // Confirmation
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text(
          'Êtes-vous sûr de vouloir supprimer cette carte grise ?',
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
      setState(() => _isLoading = true);
      final success = await CarteGriseService.deleteCarte(id);

      if (mounted) {
        setState(() => _isLoading = false);

        if (success) {
          _loadCartes();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Carte grise supprimée avec succès"),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Erreur lors de la suppression"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur : $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  // ------------------------ UI -------------------------

  @override
  Widget build(BuildContext context) {
    // Ensuring localization matches
    // final appLoc = AppLocalizations.of(context);
    // Not using keys yet for specific fields as they might not exist,
    // sticking to French/Hardcoded until keys are added.

    return Scaffold(
      drawer: Mydrawer(),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color.fromRGBO(4, 92, 165, 1),
              Color.fromRGBO(3, 155, 229, 1),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildStats(),
              Expanded(child: _buildList()),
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
              AppLocalizations.of(context)!.carteGriseManagement,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Colors.white),
            onPressed: () => _showAddDialog(),
          ),
        ],
      ),
    );
  }

  Widget _buildStats() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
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
        child: Row(
          children: [
            const Icon(Icons.description, color: Colors.orange, size: 32),
            const SizedBox(width: 16),
            Text(
              "${_cartes.length} cartes grises",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: _cartes.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.description, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    AppLocalizations.of(context)!.noCarteGrises,
                    style: TextStyle(color: Colors.grey[600], fontSize: 18),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _cartes.length,
              itemBuilder: (context, i) => _buildCard(_cartes[i]),
            ),
    );
  }

  Widget _buildCard(Map<String, dynamic> carte) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.description, color: Colors.orange),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  "${AppLocalizations.of(context)!.serialNumber} : ${carte['numero_serie']?.toString() ?? ''}",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _info(
            AppLocalizations.of(context)!.vehicle,
            _formatVehicule(carte['vehicule']),
          ),
          _info(
            AppLocalizations.of(context)!.owner,
            carte["proprietaire"]?.toString() ?? '',
          ),
          _info(
            AppLocalizations.of(context)!.address,
            carte["adresse"]?.toString() ?? 'N/A',
          ),
          _info(
            AppLocalizations.of(context)!.fiscalPower,
            carte["puissance_fiscale"]?.toString() ?? '',
          ),
          _info(
            AppLocalizations.of(context)!.emissionDate,
            carte["date_emission"]?.toString() ?? '',
          ),
          _info(
            AppLocalizations.of(context)!.expirationDate,
            carte["date_expiration"]?.toString() ?? '',
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue),
                onPressed: () => _showAddDialog(carte),
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _delete(carte["id"]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _info(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "$label : ",
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  // ------------------------ FORM -------------------------

  void _showAddDialog([Map<String, dynamic>? carte]) {
    bool isEdit = carte != null;

    if (isEdit) {
      _numeroSerieController.text = carte['numero_serie']?.toString() ?? '';
      _proprietaireController.text = carte['proprietaire']?.toString() ?? '';
      _adresseController.text = carte['adresse']?.toString() ?? '';
      _puissanceFiscaleController.text =
          carte['puissance_fiscale']?.toString() ?? '';
      _dateEmissionController.text = carte['date_emission']?.toString() ?? '';
      _dateExpirationController.text =
          carte['date_expiration']?.toString() ?? '';
      _selectedVehiculeId = carte['vehicule_id'];
    } else {
      _numeroSerieController.clear();
      _proprietaireController.clear();
      _adresseController.clear();
      _puissanceFiscaleController.clear();
      _dateEmissionController.clear();
      _dateExpirationController.clear();
      _selectedVehiculeId = null;
    }

    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) =>
            _form(isEdit, isEdit ? carte['id'] : null),
      ),
    );
  }

  Widget _form(bool edit, int? id) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 24,
        left: 24,
        right: 24,
      ),
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
      ),
      child: Column(
        children: [
          Text(
            edit
                ? AppLocalizations.of(context)!.editCarteGrise
                : AppLocalizations.of(context)!.newCarteGrise,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _field(
                    _numeroSerieController,
                    AppLocalizations.of(context)!.serialNumber,
                    Icons.numbers,
                  ),
                  _field(
                    _proprietaireController,
                    AppLocalizations.of(context)!.owner,
                    Icons.person,
                  ),
                  _field(
                    _adresseController,
                    AppLocalizations.of(context)!.address,
                    Icons.location_on,
                  ),
                  _field(
                    _puissanceFiscaleController,
                    AppLocalizations.of(context)!.fiscalPower,
                    Icons.speed,
                  ),
                  _buildVehiculeDropdown(),
                  _buildDateField(
                    _dateEmissionController,
                    AppLocalizations.of(context)!.emissionDate,
                    Icons.calendar_today,
                  ),
                  _buildDateField(
                    _dateExpirationController,
                    AppLocalizations.of(context)!.expirationDate,
                    Icons.event,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      edit ? _update(id!) : _create();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromRGBO(4, 92, 165, 1),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      edit
                          ? AppLocalizations.of(context)!.edit
                          : AppLocalizations.of(context)!.add,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehiculeDropdown() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: AppLocalizations.of(context)!.vehicle,
          prefixIcon: const Icon(Icons.directions_car),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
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
      ),
    );
  }

  Widget _field(TextEditingController c, String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
          filled: true,
          fillColor: Colors.grey.withOpacity(0.1),
        ),
      ),
    );
  }

  Widget _buildDateField(
    TextEditingController controller,
    String label,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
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
            prefixIcon: Icon(icon),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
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
      ),
    );
  }

  String? _validateForm() {
    if (_numeroSerieController.text.trim().isEmpty) {
      return "Le numéro de série est requis";
    }
    if (_proprietaireController.text.trim().isEmpty) {
      return "Le nom du propriétaire est requis";
    }
    final emission = _dateEmissionController.text.trim();
    final expiration = _dateExpirationController.text.trim();
    if (emission.isEmpty) return "La date d'émission est requise";
    if (expiration.isEmpty) return "La date d'expiration est requise";
    try {
      final d1 = DateTime.parse(emission);
      final d2 = DateTime.parse(expiration);
      if (d2.isBefore(d1)) {
        return "La date d'expiration doit être après la date d'émission";
      }
    } catch (_) {
      return "Format de date invalide (YYYY-MM-DD)";
    }
    return null;
  }
}
