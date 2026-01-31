import 'package:flutter/material.dart';
import '../menu/drawer.widget.dart';
import 'package:voyage/l10n/app_localizations.dart';

class Home extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Mydrawer(),
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.appTitle,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF2196F3),
        elevation: 0,
        centerTitle: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
          children: [
            _buildManagementCard(
              context,
              AppLocalizations.of(context)!.financialManagement,
              Icons.account_balance,
              Colors.green,
              () {
                Navigator.pushNamed(context, '/gestion-financiere');
              },
            ),
            _buildManagementCard(
              context,
              AppLocalizations.of(context)!.administrativeManagement,
              Icons.admin_panel_settings,
              Colors.blue,
              () {
                Navigator.pushNamed(context, '/gestion-administrative');
              },
            ),
            _buildManagementCard(
              context,
              AppLocalizations.of(context)!.fuelManagement,
              Icons.local_gas_station,
              Colors.orange,
              () {
                Navigator.pushNamed(context, '/gestion-carburant');
              },
            ),
            _buildManagementCard(
              context,
              AppLocalizations.of(context)!.maintenanceManagementTitle,
              Icons.build,
              Colors.purple,
              () {
                Navigator.pushNamed(context, '/gestion-entretien');
              },
            ),
            _buildManagementCard(
              context,
              AppLocalizations.of(context)!.mileageTrackingTitle,
              Icons.speed,
              Colors.red,
              () {
                Navigator.pushNamed(context, '/suivi-kilometrage');
              },
            ),
            _buildManagementCard(
              context,
              AppLocalizations.of(context)!.vehicleManagement,
              Icons.directions_car,
              Colors.teal,
              () {
                Navigator.pushNamed(context, '/gestion-vehicules');
              },
            ),
            _buildManagementCard(
              context,
              AppLocalizations.of(context)!.insuranceManagement,
              Icons.assignment,
              Colors.teal,
              () {
                Navigator.pushNamed(context, '/gestion-assurance');
              },
            ),
            _buildManagementCard(
              context,
              AppLocalizations.of(context)!.carteGriseManagement,
              Icons.credit_card,
              Colors.teal,
              () {
                Navigator.pushNamed(context, '/gestion-carte-grise');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManagementCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: color),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
