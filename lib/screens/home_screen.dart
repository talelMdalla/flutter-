import 'package:flutter/material.dart';
import '../utils/colors.dart';
import '../models/user_model.dart';
import '../models/worker_model.dart';
import '../services/api_service.dart';
import '../widgets/search_widget.dart';
import '../widgets/worker_card.dart';
import 'reservations_screen.dart';
import 'worker_detail_screen.dart';
import 'message_list_screen.dart';
import 'profile_screen.dart'; // Import pour profil
import 'accueil_screen.dart'; // ✅ Nouveau : Import pour Accueil
import 'create_publication_screen.dart'; // ✅ Nouveau : Import pour créer (worker)

class HomeScreen extends StatefulWidget {
  final UserModel user;

  const HomeScreen({Key? key, required this.user}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late UserModel _currentUser;
  int _currentIndex = 0; // Default : Accueil (index 0)
  List<WorkerModel> _workers = [];
  bool _isLoading = true;
  String _selectedCategory = 'Plomberie';
  String _selectedGovernorate = 'Tunis';

  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
    _loadWorkers(); // Charge pour Rechercher (index 1)
  }

  Future<void> _loadWorkers() async {
    try {
      setState(() => _isLoading = true);
      final workers = await ApiService.searchWorkers(
          _selectedCategory, _selectedGovernorate);
      setState(() {
        _workers = workers;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur chargement: $e')),
      );
    }
  }

  Future<void> _searchWorkers(String category, String governorate) async {
    setState(() => _selectedCategory = category);
    setState(() => _selectedGovernorate = governorate);
    await _loadWorkers();
  }

  void _viewWorker(WorkerModel worker) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WorkerDetailScreen(worker: worker, user: _currentUser),
      ),
    );
  }

  void _switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    // Widgets pour chaque tab (embed pour fluidité)
    Widget body;
    switch (_currentIndex) {
      case 0: // Accueil (nouveau)
        body = AccueilScreen(
            userType: _currentUser.type,
            userId: _currentUser.id.toString()); // ✅ Fix : Passe userId
        break;
      case 1: // Rechercher
        body = Column(
          children: [
            SearchWidget(onSearch: _searchWorkers),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _workers.isEmpty
                      ? const Center(child: Text('Aucun worker trouvé'))
                      : ListView.builder(
                          itemCount: _workers.length,
                          itemBuilder: (context, index) {
                            final worker = _workers[index];
                            return WorkerCard(
                              worker: worker,
                              onTap: () => _viewWorker(worker),
                            );
                          },
                        ),
            ),
          ],
        );
        break;
      case 2: // Reservations
        body = ReservationsScreen(user: _currentUser);
        break;
      case 3: // Messages
        body = MessageListScreen(
          currentUserId: _currentUser.id,
          userType: _currentUser.type,
        );
        break;
      case 4: // Profil
        body = ProfileScreen(
            user: _currentUser,
            onUserChanged: (u) {
              setState(() => _currentUser = u);
            });
        break;
      default:
        body = const SizedBox();
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            // ✅ Fix : Photo + nom/prénom côte à côte (décalée)
            Container(
              margin: const EdgeInsets.only(right: 12), // Décalage léger
              child: CircleAvatar(
                radius: 20,
                backgroundImage: _currentUser.profileImage != null &&
                        _currentUser.profileImage!.isNotEmpty
                    ? NetworkImage(
                        ApiService.fileUrl(_currentUser.profileImage))
                    : null,
                backgroundColor: Colors.white,
                child: _currentUser.profileImage == null ||
                        _currentUser.profileImage!.isEmpty
                    ? Text(
                        _currentUser.prenom.isNotEmpty
                            ? _currentUser.prenom[0].toUpperCase()
                            : 'U',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      )
                    : null,
              ),
            ),
            Expanded(
              child: Text(
                '${_currentUser.prenom} ${_currentUser.nom}',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          // Khedma TN à droite
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Text(
              'Khedma TN',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          // ✅ Nouveau : Bouton créer pour worker seulement (block if)
          if (_currentUser.type == 'WORKER') ...[
            IconButton(
              icon: const Icon(Icons.add, color: Colors.white),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CreatePublicationScreen(
                      userId: _currentUser.id.toString()),
                ),
              ).then((_) {
                // Refresh Accueil si ouvert
                if (_currentIndex == 0) {
                  // Nav back ou refresh (simulé)
                }
              }),
              tooltip: 'Créer publication',
            ),
          ],
        ],
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: body,
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: _switchTab,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home), // ✅ Nouveau : Accueil
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Rechercher',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Reservations',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.message),
            label: 'Messages',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
