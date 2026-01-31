import 'package:flutter/material.dart';
import '../Menu/drawer.widget.dart';
import '../services/api_service.dart';
import 'package:voyage/l10n/app_localizations.dart';

class GestionVehiculesPage extends StatefulWidget {
  const GestionVehiculesPage({Key? key}) : super(key: key);

  @override
  State<GestionVehiculesPage> createState() => _GestionVehiculesPageState();
}

class _GestionVehiculesPageState extends State<GestionVehiculesPage> {
  final TextEditingController _marqueController = TextEditingController();
  final TextEditingController _modeleController = TextEditingController();
  final TextEditingController _immatriculationController =
      TextEditingController();
  final TextEditingController _carburantController = TextEditingController();
  final TextEditingController _chevauxController = TextEditingController();
  final TextEditingController _anneeController = TextEditingController();

  final List<Map<String, dynamic>> _vehicules = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadVehicules();
  }

  Future<void> _loadVehicules() async {
    setState(() => _isLoading = true);
    try {
      final vehicules = await VoitureService.getVoitures();
      setState(() {
        _vehicules.clear();
        _vehicules.addAll(vehicules.map((v) => v as Map<String, dynamic>));
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erreur: ${e.toString()}')));
      }
    } finally {
      setState(() => _isLoading = false);
    }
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
                        AppLocalizations.of(context)!.carManagement,
                        style: TextStyle(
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
                      onPressed: () => _showAddVehiculeDialog(context),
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
                        'Véhicules',
                        '${_vehicules.length}',
                        Icons.directions_car,
                        Colors.teal,
                      ),
                    ),
                  ],
                ),
              ),
              // Vehicules List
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
                      : _vehicules.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.directions_car_outlined,
                                size: 80,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                AppLocalizations.of(context)!.noVehicles,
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
                          itemCount: _vehicules.length,
                          itemBuilder: (context, index) {
                            return _buildVehiculeCard(_vehicules[index], index);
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
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehiculeCard(Map<String, dynamic> vehicule, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.teal.withOpacity(0.3), width: 1),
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
                  color: Colors.teal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.directions_car,
                  color: Colors.teal,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${vehicule['marque']} ${vehicule['modele']}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      vehicule['immatriculation'] ?? '',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.05),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    Icons.calendar_today,
                    AppLocalizations.of(context)!.year,
                    _formatDate(vehicule['annee']),
                  ),
                ),
                Container(width: 1, height: 30, color: Colors.grey[300]),
                Expanded(
                  child: _buildInfoItem(
                    Icons.local_gas_station,
                    AppLocalizations.of(context)!.fuel,
                    vehicule['carburant'] ?? 'N/A',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                onPressed: () => _showEditVehiculeDialog(context, index),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: () => _deleteVehicule(vehicule['id']),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    if (date is String) {
      // Si c'est une chaîne au format "YYYY-MM-DD", extraire juste l'année
      if (date.contains('-')) {
        return date.split('-')[0];
      }
      return date;
    }
    return date.toString();
  }

  void _showAddVehiculeDialog(BuildContext context, [int? index]) {
    final isEditing = index != null;
    if (isEditing && index! < _vehicules.length) {
      final vehicule = _vehicules[index];
      _marqueController.text = vehicule['marque'] ?? '';
      _modeleController.text = vehicule['modele'] ?? '';
      _immatriculationController.text = vehicule['immatriculation'] ?? '';
      // Formater l'année depuis la date
      final annee = _formatDate(vehicule['annee']);
      _anneeController.text = annee != 'N/A' ? annee : '';
      _carburantController.text = vehicule['carburant'] ?? '';
      _chevauxController.text = vehicule['chevaux'] ?? '';
    } else {
      _marqueController.clear();
      _modeleController.clear();
      _immatriculationController.clear();
      _anneeController.clear();
      _carburantController.clear();
      _chevauxController.clear();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isEditing
                      ? AppLocalizations.of(context)!.editVehicle
                      : AppLocalizations.of(context)!.newVehicle,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _marqueController,
                  decoration: InputDecoration(
                    labelText: '${AppLocalizations.of(context)!.brand} *',
                    prefixIcon: const Icon(Icons.branding_watermark),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    filled: true,
                    fillColor: Colors.grey.withOpacity(0.05),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _modeleController,
                  decoration: InputDecoration(
                    labelText: '${AppLocalizations.of(context)!.model} *',
                    prefixIcon: const Icon(Icons.label),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    filled: true,
                    fillColor: Colors.grey.withOpacity(0.05),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _immatriculationController,
                  decoration: InputDecoration(
                    labelText:
                        '${AppLocalizations.of(context)!.registration} *',
                    prefixIcon: const Icon(Icons.confirmation_number),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    filled: true,
                    fillColor: Colors.grey.withOpacity(0.05),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _anneeController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: '${AppLocalizations.of(context)!.year} *',
                          prefixIcon: const Icon(Icons.calendar_today),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          filled: true,
                          fillColor: Colors.grey.withOpacity(0.05),
                          hintText: 'Ex: 2020',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _chevauxController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText:
                              '${AppLocalizations.of(context)!.horsepower} *',
                          prefixIcon: const Icon(Icons.speed),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          filled: true,
                          fillColor: Colors.grey.withOpacity(0.05),
                          hintText: 'Ex: 150',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _carburantController,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.fuelType,
                    prefixIcon: const Icon(Icons.local_gas_station),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    filled: true,
                    fillColor: Colors.grey.withOpacity(0.05),
                    hintText:
                        '${AppLocalizations.of(context)!.gasoline} / ${AppLocalizations.of(context)!.diesel}',
                  ),
                ),
                const Spacer(),
                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      if (isEditing) {
                        _updateVehicule(index!);
                      } else {
                        _createVehicule();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromRGBO(4, 92, 165, 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: Text(
                      isEditing
                          ? AppLocalizations.of(context)!.edit
                          : AppLocalizations.of(context)!.add,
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

  Future<void> _createVehicule() async {
    // Validation des champs requis
    if (_marqueController.text.trim().isEmpty ||
        _modeleController.text.trim().isEmpty ||
        _immatriculationController.text.trim().isEmpty ||
        _anneeController.text.trim().isEmpty ||
        _chevauxController.text.trim().isEmpty ||
        _carburantController.text.trim().isEmpty) {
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

    // Validation du format de l'année
    final anneeInt = int.tryParse(_anneeController.text.trim());
    if (anneeInt == null ||
        anneeInt < 1900 ||
        anneeInt > DateTime.now().year + 1) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.invalidYear),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    // Validation du carburant
    final carburant = _carburantController.text.trim();
    if (carburant != 'Essence' && carburant != 'Diesel') {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.invalidFuel),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    // Préparer les données (user_id sera ajouté automatiquement par le backend)
    final data = {
      'marque': _marqueController.text.trim(),
      'modele': _modeleController.text.trim(),
      'immatriculation': _immatriculationController.text.trim(),
      'annee':
          '${_anneeController.text.trim()}-01-01', // Format date attendu par Laravel
      'chevaux': _chevauxController.text.trim(),
      'carburant': carburant,
      // user_id n'est plus nécessaire - récupéré automatiquement par le backend depuis le token JWT
    };

    if (mounted) {
      Navigator.pop(context);
    }

    try {
      final result = await VoitureService.createVoiture(data);
      if (result != null && mounted) {
        _loadVehicules();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.vehicleAdded),
            backgroundColor: Colors.green,
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erreur lors de l\'ajout. Veuillez réessayer.'),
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

  Future<void> _updateVehicule(int index) async {
    if (index >= _vehicules.length) return;

    final vehicule = _vehicules[index];

    // Validation des champs requis
    if (_marqueController.text.trim().isEmpty ||
        _modeleController.text.trim().isEmpty ||
        _immatriculationController.text.trim().isEmpty ||
        _anneeController.text.trim().isEmpty ||
        _chevauxController.text.trim().isEmpty ||
        _carburantController.text.trim().isEmpty) {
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

    // Validation du format de l'année
    final anneeInt = int.tryParse(_anneeController.text.trim());
    if (anneeInt == null ||
        anneeInt < 1900 ||
        anneeInt > DateTime.now().year + 1) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.invalidYear),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    // Validation du carburant
    final carburant = _carburantController.text.trim();
    if (carburant != 'Essence' && carburant != 'Diesel') {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.invalidFuel),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    final data = {
      'marque': _marqueController.text.trim(),
      'modele': _modeleController.text.trim(),
      'immatriculation': _immatriculationController.text.trim(),
      'annee': '${_anneeController.text.trim()}-01-01',
      'chevaux': _chevauxController.text.trim(),
      'carburant': carburant,
      // user_id n'est plus nécessaire - le backend vérifie que la voiture appartient à l'utilisateur
    };

    if (mounted) {
      Navigator.pop(context);
    }

    try {
      final result = await VoitureService.updateVoiture(vehicule['id'], data);
      if (result != null && mounted) {
        _loadVehicules();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.vehicleUpdated),
            backgroundColor: Colors.green,
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Erreur lors de la modification. Veuillez réessayer.',
            ),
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

  Future<void> _deleteVehicule(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.confirmDelete),
        content: Text(AppLocalizations.of(context)!.deleteVehicleConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              AppLocalizations.of(context)!.delete,
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final success = await VoitureService.deleteVoiture(id);
        if (success && mounted) {
          _loadVehicules();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context)!.vehicleDeleted),
              backgroundColor: Colors.green,
            ),
          );
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Erreur lors de la suppression. Veuillez réessayer.',
              ),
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
  }

  void _showEditVehiculeDialog(BuildContext context, int index) {
    _showAddVehiculeDialog(context, index);
  }

  @override
  void dispose() {
    _marqueController.dispose();
    _modeleController.dispose();
    _immatriculationController.dispose();
    _carburantController.dispose();
    _chevauxController.dispose();
    _anneeController.dispose();
    super.dispose();
  }
}
