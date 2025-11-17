import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/auth_service.dart';
import '../../services/pharmacie_service.dart';
import '../../utils/session_manager.dart';
import '../../models/user.dart';
import '../../models/pharmacie.dart';
import 'statut_demande_screen.dart';
import 'client_pharmacie_screen.dart';
import '../pharmacien/pharmacien_home_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();
  final PharmacieService _pharmacieService = PharmacieService();
  late Future<User> _userFuture;
  File? _pickedImageFile;
  String _pharmacieStatusMessage = "Vérifier le statut...";

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
    _checkPharmacieStatus();
  }

  void _loadUserProfile() {
    setState(() {
      _userFuture = SessionManager.getAuthToken().then((token) {
        if (token != null) {
          return _authService.fetchUserProfile(token);
        } else {
          if (context.mounted)
            Navigator.pushReplacementNamed(context, '/login');
          throw Exception('Session expirée ou non démarrée.');
        }
      });
    });
  }

  Future<void> _checkPharmacieStatus() async {
    final storedId = await SessionManager.getPharmacieId();
    if (storedId == null || storedId == 0) {
      if (mounted)
        setState(() => _pharmacieStatusMessage = "Soumettre une demande");
      return;
    }
    try {
      final pharmacie = await _pharmacieService.fetchPharmacieById(storedId);
      if (mounted) {
        setState(() {
          _pharmacieStatusMessage =
              "Statut: ${pharmacie.statut.replaceAll('_', ' ').toUpperCase()}";
        });
      }
    } catch (e) {
      await SessionManager.savePharmacieId(0);
      if (mounted)
        setState(() => _pharmacieStatusMessage = "Demande expirée/invalide");
    }
  }

  Future<void> _handleManagePharmacie() async {
    final messenger = ScaffoldMessenger.of(context);
    final int? storedId = await SessionManager.getPharmacieId();

    if (storedId == null || storedId == 0) {
      if (mounted) {
        final needsRefresh = await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const PharmacieScreen()),
        );
        if (needsRefresh == true) await _checkPharmacieStatus();
      }
      return;
    }

    messenger.showSnackBar(
      const SnackBar(
          content: Text('🔄 Vérification du statut de la demande...')),
    );

    try {
      final Pharmacie pharmacie =
          await _pharmacieService.fetchPharmacieById(storedId);
      Widget destination;
      bool shouldClearId = false;

      switch (pharmacie.statut) {
        case 'APPROUVE':
          destination = const PharmacienHomeScreen();
          break;
        case 'EN_ATTENTE':
          destination = StatutDemandeScreen(pharmacie: pharmacie);
          break;
        case 'REJETE':
        default:
          await SessionManager.savePharmacieId(0);
          destination = const PharmacieScreen();
          shouldClearId = true;
          break;
      }

      if (mounted) {
        final needsRefresh = await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => destination),
        );
        if (needsRefresh == true || !shouldClearId)
          await _checkPharmacieStatus();
      }
    } catch (e) {
      messenger.showSnackBar(
        const SnackBar(
            content: Text(
                '❌ Erreur: L\'ID de la demande n\'est plus valide. Redirection vers le formulaire.')),
      );
      await SessionManager.savePharmacieId(0);
      if (mounted) {
        await _checkPharmacieStatus();
        await Navigator.push(context,
            MaterialPageRoute(builder: (context) => const PharmacieScreen()));
      }
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedImage =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 75);

    if (pickedImage != null) {
      final imageFile = File(pickedImage.path);
      setState(() => _pickedImageFile = imageFile);
      _uploadProfilePicture(imageFile);
    }
  }

  void _uploadProfilePicture(File imageFile) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
        const SnackBar(content: Text('🔄 Téléchargement de la photo...')));
    try {
      await Future.delayed(const Duration(seconds: 2));
      messenger.showSnackBar(const SnackBar(
          content: Text('✅ Photo de profil mise à jour avec succès!')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('❌ Échec: $e')));
      if (mounted) setState(() => _pickedImageFile = null);
    }
  }

  Widget _buildInfoRow(
      {required IconData icon, required String title, required String value}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20),
          const SizedBox(width: 10),
          Text('$title : ',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(
            child: Text(
              value.isEmpty ? 'Non renseigné' : value,
              style: TextStyle(
                  color: value.isEmpty ? Colors.grey : Colors.grey[700]),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderSection(BuildContext context, User user) {
    ImageProvider? imageProvider;
    if (_pickedImageFile != null) {
      imageProvider = FileImage(_pickedImageFile!);
    } else if (user.profileImageUrl != null &&
        user.profileImageUrl!.isNotEmpty) {
      imageProvider = NetworkImage(user.profileImageUrl!);
    }

    final displayName = user.firstName.isNotEmpty
        ? '${user.firstName} ${user.lastName}'
        : user.username;

    return Column(
      children: [
        GestureDetector(
          onTap: _pickImage,
          child: Stack(
            alignment: Alignment.bottomRight,
            children: [
              CircleAvatar(radius: 60, backgroundImage: imageProvider),
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                padding: const EdgeInsets.all(6),
                child: const Icon(Icons.camera_alt, size: 20),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        Text('Bienvenue, $displayName',
            style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary)),
      ],
    );
  }

  Widget _buildPersonalInfoCard(BuildContext context, User user) {
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Détails du Compte',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.primary)),
            const Divider(height: 20, thickness: 1),
            _buildInfoRow(
                icon: Icons.person_outline,
                title: 'Prénom',
                value: user.firstName),
            _buildInfoRow(
                icon: Icons.person_outline, title: 'Nom', value: user.lastName),
            _buildInfoRow(
                icon: Icons.alternate_email,
                title: 'Nom d\'utilisateur',
                value: user.username),
            _buildInfoRow(
                icon: Icons.email_outlined, title: 'Email', value: user.email),
            _buildInfoRow(
                icon: Icons.security, title: 'Rôle', value: user.role),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton.icon(
          icon: const Icon(Icons.store),
          label: Text('Gérer ma pharmacie ($_pharmacieStatusMessage)'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 15),
            backgroundColor: Theme.of(context).colorScheme.secondary,
            foregroundColor: Colors.white,
            elevation: 3,
          ),
          onPressed: _handleManagePharmacie,
        ),
        const SizedBox(height: 20),
        TextButton.icon(
          icon: const Icon(Icons.logout),
          label: const Text('Se déconnecter'),
          style: TextButton.styleFrom(
              foregroundColor: Colors.red,
              padding: const EdgeInsets.symmetric(vertical: 15)),
          onPressed: () async {
            await SessionManager.clearSession();
            if (context.mounted)
              Navigator.pushReplacementNamed(context, '/login');
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text("Mon Profil"),
          backgroundColor: Theme.of(context).colorScheme.primary),
      body: FutureBuilder<User>(
        future: _userFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Erreur de chargement du profil: ${snapshot.error}",
                        textAlign: TextAlign.center),
                    const SizedBox(height: 20),
                    ElevatedButton(
                        onPressed: _loadUserProfile,
                        child: const Text("Réessayer")),
                  ],
                ),
              ),
            );
          } else if (!snapshot.hasData) {
            return const Center(child: Text("Utilisateur non trouvé."));
          }

          final user = snapshot.data!;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeaderSection(context, user),
                const SizedBox(height: 30),
                _buildPersonalInfoCard(context, user),
                const SizedBox(height: 30),
                _buildActionButtons(context),
              ],
            ),
          );
        },
      ),
    );
  }
}
