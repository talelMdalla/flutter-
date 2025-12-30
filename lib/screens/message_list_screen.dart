import 'package:flutter/material.dart';
import '../utils/colors.dart';
import '../services/api_service.dart';
import 'chat_screen.dart'; // Import pour ChatScreen

class MessageListScreen extends StatefulWidget {
  final String currentUserId;
  final String userType; // 'CLIENT' ou 'WORKER'

  const MessageListScreen({
    Key? key,
    required this.currentUserId,
    required this.userType,
  }) : super(key: key);

  @override
  State<MessageListScreen> createState() => _MessageListScreenState();
}

class _MessageListScreenState extends State<MessageListScreen> {
  List<Map<String, dynamic>> _contacts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    setState(() => _isLoading = true);
    try {
      _contacts = await ApiService.getAllConversations(widget.currentUserId);
      // Filtre par userType (workers pour client, clients pour worker – assume backend retourne tous interactés)
      _contacts = _contacts.where((contact) {
        // Assume backend retourne contacts de type opposé
        return true; // Ou filter par type si ajouté
      }).toList();
      setState(() => _isLoading = false);
    } catch (e) {
      print('Debug load contacts: Erreur = $e');
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erreur: $e')));
      setState(() => _isLoading = false);
    }
  }

  void _openChat(Map<String, dynamic> contact) {
    final contactId = contact['other_id'].toString();
    final contactName = '${contact['prenom']} ${contact['nom']}';
    final profileImage = contact['profile_image'] as String? ?? '';
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          currentUserId: widget.currentUserId, // ID actuel
          otherUserId: contactId,
          otherUserName: contactName,
          otherProfileImage: profileImage, // Photo contact
        ),
      ),
    ).then((_) => _loadContacts()); // Refresh
  }

  @override
  Widget build(BuildContext context) {
    final title =
        widget.userType == 'WORKER' ? 'Messages Clients' : 'Messages Workers';
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _contacts.isEmpty
              ? Center(
                  child: Text(widget.userType == 'WORKER'
                      ? 'Aucun message client'
                      : 'Aucun message worker'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _contacts.length,
                  itemBuilder: (context, index) {
                    final contact = _contacts[index];
                    final contactId = contact['other_id'].toString();
                    final contactName =
                        '${contact['prenom']} ${contact['nom']}';
                    final lastContent =
                        contact['last_content'] as String? ?? 'Aucun message';
                    final unreadCount = contact['unread_count'] as int? ?? 0;
                    final profileImage =
                        contact['profile_image'] as String? ?? '';
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: ListTile(
                        leading: CircleAvatar(
                          radius: 30,
                          backgroundImage: profileImage.isNotEmpty
                              ? NetworkImage(ApiService.fileUrl(profileImage))
                              : null,
                          backgroundColor: AppColors.primary.withOpacity(0.1),
                          child: profileImage.isEmpty
                              ? Text(
                                  // ✅ Fix : Safe cast et [0]
                                  (contact['prenom'] as String).isNotEmpty
                                      ? (contact['prenom'] as String)[0]
                                          .toUpperCase()
                                      : 'U',
                                  style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary),
                                )
                              : null,
                        ),
                        title: Text(contactName),
                        subtitle: Text(
                          lastContent.length > 30
                              ? '${lastContent.substring(0, 30)}...'
                              : lastContent,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: unreadCount > 0
                            ? Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.blue,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  unreadCount > 99
                                      ? '99+'
                                      : unreadCount.toString(),
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 12),
                                ),
                              )
                            : null,
                        onTap: () => _openChat(contact),
                      ),
                    );
                  },
                ),
    );
  }
}
