import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:voyage/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Pages/profile_photo.page.dart';

class Mydrawer extends StatefulWidget {
  @override
  State<Mydrawer> createState() => _MydrawerState();
}

class _MydrawerState extends State<Mydrawer> {
  String? _profileImagePath;
  String? _profileImageBase64;

  @override
  void initState() {
    super.initState();
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _profileImagePath = prefs.getString('face_image_path');
      _profileImageBase64 = prefs.getString('face_image_base64');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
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
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () async {
                    Navigator.pop(context);
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ProfilePhotoPage()),
                    );
                    if (result == true) {
                      _loadProfileImage();
                    }
                  },
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 60,
                        backgroundColor: Colors.white,
                        backgroundImage: _getProfileImage(),
                        child: _getProfileImage() == null
                            ? const Icon(
                                Icons.person,
                                size: 60,
                                color: Colors.grey,
                              )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            size: 20,
                            color: Colors.blue,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Photo de profil',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                TextButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ProfilePhotoPage()),
                    );
                    if (result == true) {
                      _loadProfileImage();
                    }
                  },
                  child: const Text(
                    'Gérer la photo',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            title: Text(
              AppLocalizations.of(context)!.home,
              style: TextStyle(fontSize: 22),
            ),
            leading: Icon(Icons.home, color: Colors.blue),
            trailing: Icon(Icons.arrow_right, color: Colors.blue),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, "/home");
            },
          ),
          ListTile(
            title: Text(
              AppLocalizations.of(context)!.financialManagement,
              style: TextStyle(fontSize: 22),
            ),
            leading: Icon(Icons.attach_money, color: Colors.blue),
            trailing: Icon(Icons.arrow_right, color: Colors.blue),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, "/gestion-financiere");
            },
          ),
          ListTile(
            title: Text(
              AppLocalizations.of(context)!.administrativeManagement,
              style: TextStyle(fontSize: 22),
            ),
            leading: Icon(Icons.folder, color: Colors.blue),
            trailing: Icon(Icons.arrow_right, color: Colors.blue),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, "/gestion-administrative");
            },
          ),
          ListTile(
            title: Text(
              AppLocalizations.of(context)!.fuelManagement,
              style: TextStyle(fontSize: 22),
            ),
            leading: Icon(Icons.local_gas_station, color: Colors.blue),
            trailing: Icon(Icons.arrow_right, color: Colors.blue),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, "/gestion-carburant");
            },
          ),
          ListTile(
            title: Text(
              AppLocalizations.of(context)!.maintenanceManagement,
              style: TextStyle(fontSize: 22),
            ),
            leading: Icon(Icons.build, color: Colors.blue),
            trailing: Icon(Icons.arrow_right, color: Colors.blue),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, "/gestion-entretien");
            },
          ),
          ListTile(
            title: Text(
              AppLocalizations.of(context)!.mileageTracking,
              style: TextStyle(fontSize: 22),
            ),
            leading: Icon(Icons.speed, color: Colors.blue),
            trailing: Icon(Icons.arrow_right, color: Colors.blue),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, "/suivi-kilometrage");
            },
          ),
          ListTile(
            title: Text(
              AppLocalizations.of(context)!.vehicleManagement,
              style: TextStyle(fontSize: 22),
            ),
            leading: Icon(Icons.directions_car, color: Colors.blue),
            trailing: Icon(Icons.arrow_right, color: Colors.blue),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, "/gestion-vehicules");
            },
          ),
          ListTile(
            title: Text(
              AppLocalizations.of(context)!.registrationCardManagement,
              style: TextStyle(fontSize: 22),
            ),
            leading: Icon(Icons.badge, color: Colors.blue),
            trailing: Icon(Icons.arrow_right, color: Colors.blue),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, "/gestion-carte-grise");
            },
          ),
          ListTile(
            title: Text(
              AppLocalizations.of(context)!.insuranceManagement,
              style: TextStyle(fontSize: 22),
            ),
            leading: Icon(Icons.security, color: Colors.blue),
            trailing: Icon(Icons.arrow_right, color: Colors.blue),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, "/gestion-assurance");
            },
          ),
          ListTile(
            title: Text(
              AppLocalizations.of(context)!.settings,
              style: TextStyle(fontSize: 22),
            ),
            leading: Icon(Icons.settings, color: Colors.blue),
            trailing: Icon(Icons.arrow_right, color: Colors.blue),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, "/parametres");
            },
          ),
          Divider(height: 4, color: Colors.blue),
          ListTile(
            title: const Text(
              'Photo de profil',
              style: TextStyle(fontSize: 22),
            ),
            leading: const Icon(Icons.photo_camera, color: Colors.blue),
            trailing: const Icon(Icons.arrow_right, color: Colors.blue),
            onTap: () async {
              Navigator.pop(context);
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProfilePhotoPage()),
              );
              if (result == true) {
                _loadProfileImage();
              }
            },
          ),
          Divider(height: 4, color: Colors.blue),
          ListTile(
            title: Text(
              AppLocalizations.of(context)!.logout,
              style: const TextStyle(fontSize: 22, color: Colors.red),
            ),
            leading: const Icon(Icons.logout, color: Colors.red),
            trailing: const Icon(Icons.arrow_right, color: Colors.red),
            onTap: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool("connecter", false);
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  "/authentification",
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
    );
  }

  ImageProvider? _getProfileImage() {
    if (_profileImageBase64 != null) {
      try {
        final bytes = base64Decode(_profileImageBase64!);
        return MemoryImage(bytes);
      } catch (e) {
        print('Erreur décodage image: $e');
      }
    }
    if (_profileImagePath != null) {
      final file = File(_profileImagePath!);
      if (file.existsSync()) {
        return FileImage(file);
      }
    }
    return null;
  }
}
