import 'package:flutter/material.dart';
import 'package:voyage/main.dart'; // Import for MyApp
import 'package:voyage/l10n/app_localizations.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../Menu/drawer.widget.dart';

class parameteres extends StatelessWidget {
  late SharedPreferences prefs;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Mydrawer(),
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.settings,
        ), // Fixed typo "paramteres"
        backgroundColor: Colors.blue,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Langue / Language / اللغة',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () =>
                        MyApp.setLocale(context, const Locale('fr')),
                    child: const Text("Français"),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () =>
                        MyApp.setLocale(context, const Locale('en')),
                    child: const Text("English"),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () =>
                        MyApp.setLocale(context, const Locale('ar')),
                    child: const Text("العربية"),
                  ),
                ],
              ),
              const SizedBox(height: 50),
              ElevatedButton(
                onPressed: () {
                  _onDeconnexion(context);
                },
                child: Text(
                  AppLocalizations.of(context)!.logout,
                  style: TextStyle(fontSize: 30, color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromRGBO(4, 92, 165, 1),
                  minimumSize: Size.fromHeight(50),
                  iconColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ell ma tekmel bch t insicalizii bch tet3ada leli ba3d = Await
  Future<void> _onDeconnexion(BuildContext context) async {
    prefs = await SharedPreferences.getInstance();
    // connecté nafsha ( key ) li fel inscription
    prefs.setBool('connecter', false);
    // ferme toutes les pages o retourne lel inscription
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/authentification',
      (Route<dynamic> route) => false,
    );
  }
}
