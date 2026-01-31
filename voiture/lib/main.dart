import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:voyage/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voyage/Pages/gestion_assurance.page.dart';
import 'package:voyage/Pages/gestion_carte_grise.page.dart';
import 'package:voyage/Pages/parametres.page.dart';
import 'Pages/home.page.dart';
import 'Pages/inscription.page.dart';
import 'Pages/authentification.page.dart';
import 'Pages/gestion_financiere.page.dart';
import 'Pages/gestion_administrative.page.dart';
import 'Pages/gestion_carburant.page.dart';
import 'Pages/gestion_entretien.page.dart';
import 'Pages/suivi_kilometrage.page.dart';
import 'Pages/gestion_vehicules.page.dart';
//import 'Pages/face_scan.page.dart';
import 'Pages/profile_photo.page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  static void setLocale(BuildContext context, Locale newLocale) {
    _MyAppState? state = context.findAncestorStateOfType<_MyAppState>();
    state?.setLocale(newLocale);
  }

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale? _locale;

  void setLocale(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  final routes = {
    '/inscription': (context) => InscriptionPage(),
    '/home': (context) => Home(),
    '/authentification': (context) => AuthentificationPage(),
    '/parametres': (context) => parameteres(),
    '/gestion-financiere': (context) => GestionFinancierePage(),
    '/gestion-administrative': (context) => GestionAdministrativePage(),
    '/gestion-carburant': (context) => GestionCarburantPage(),
    '/gestion-entretien': (context) => GestionEntretienPage(),
    '/suivi-kilometrage': (context) => SuiviKilometragePage(),
    '/gestion-vehicules': (context) => GestionVehiculesPage(),
    // '/face-scan': (context) => FaceScanPage(),
    '/gestion-carte-grise': (context) => GestionCarteGrisePage(),
    '/gestion-assurance': (context) => GestionAssurancePage(),
    '/profile-photo': (context) => ProfilePhotoPage(),
  };

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      routes: routes,
      // Localization Configuration
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'), // English
        Locale('fr'), // French
        Locale('ar'), // Arabic
      ],
      locale: _locale,
      // Default to French if not specified or system locale match
      localeResolutionCallback: (locale, supportedLocales) {
        if (_locale != null) return _locale;

        if (locale != null) {
          for (var supportedLocale in supportedLocales) {
            if (supportedLocale.languageCode == locale.languageCode) {
              return supportedLocale;
            }
          }
        }
        return supportedLocales.firstWhere(
          (element) => element.languageCode == 'fr',
        );
      },
      title: 'Flutter Voyage app',
      debugShowCheckedModeBanner: false,
      // y7el direct el home ken el user connecté ken fama data (snapshot) yaffichi snn false
      home: FutureBuilder(
        future: SharedPreferences.getInstance(),
        builder: (context, snapshot) {
          bool B = snapshot.data?.getBool("connecter") ?? false;
          if (B) {
            return Home();
          } else {
            return AuthentificationPage();
          }
        },
      ),
    );
  }
}
