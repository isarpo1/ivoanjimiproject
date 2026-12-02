import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/api/api_client.dart';
import '../../core/storage/token_storage.dart';
import '../auth/auth_flow_screen.dart';
import '../saved/saved_stays_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const purple = Color(0xFF896AFB);
  static const darkText = Color(0xFF181820);
  static const background = Color(0xFFF8F7FB);

  Map<String, dynamic>? _user;

  bool _loading = true;
  bool _becomingHost = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final token = await TokenStorage.getToken();

      if (token == null || token.isEmpty) {
        throw Exception('You are not signed in.');
      }

      final response = await ApiClient.get('/users/me', token: token);

      if (!mounted) return;

      setState(() {
        _user = Map<String, dynamic>.from(response);
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  Future<void> _becomeHost() async {
    if (_becomingHost) return;

    setState(() {
      _becomingHost = true;
    });

    try {
      final token = await TokenStorage.getToken();

      if (token == null || token.isEmpty) {
        throw Exception('You are not signed in.');
      }

      await ApiClient.patch('/users/me/become-host', body: {}, token: token);

      await _loadProfile();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your account is now ready for hosting.')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _becomingHost = false;
        });
      }
    }
  }

  Future<void> _logout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text('Log out?'),
          content: const Text(
            'You’ll need to sign in again to access your account.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              style: FilledButton.styleFrom(backgroundColor: purple),
              child: const Text('Log out'),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true) return;

    await TokenStorage.deleteToken();

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthFlowScreen()),
      (_) => false,
    );
  }
@override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: background,

    appBar: AppBar(
      backgroundColor: background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_rounded,
          color: darkText,
          size: 26,
        ),
        onPressed: () {
          Navigator.of(context).pop();
        },
      ),
    ),

    body: SafeArea(
      child: _loading
          ? const Center(
              child: CircularProgressIndicator(
                color: purple,
              ),
            )
          : _error != null
              ? _buildError()
              : RefreshIndicator(
                  color: purple,
                  onRefresh: _loadProfile,
                  child: _buildProfile(),
                ),
    ),
  );
}
Widget _buildError() {
  return Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.person_off_outlined,
            size: 52,
            color: Colors.black38,
          ),
          const SizedBox(height: 16),
          Text(
            'Couldn’t load your profile',
            style: GoogleFonts.urbanist(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: darkText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _error ?? '',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _loadProfile,
            style: FilledButton.styleFrom(
              backgroundColor: purple,
            ),
            child: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}
  Widget _buildProfile() {
    final firstName = (_user?['firstName'] ?? '').toString().trim();

    final lastName = (_user?['lastName'] ?? '').toString().trim();

    final email = (_user?['email'] ?? '').toString().trim();

    final phone = (_user?['phone'] ?? '').toString().trim();

    final isHost = _user?['isHost'] == true;

    final fullName = '$firstName $lastName'.trim();

    final initials = [
      if (firstName.isNotEmpty) firstName[0],
      if (lastName.isNotEmpty) lastName[0],
    ].join().toUpperCase();

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 110),
      children: [
        Text(
          'Profile',
          style: GoogleFonts.urbanist(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            color: darkText,
          ),
        ),

        const SizedBox(height: 22),

        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Row(
            children: [
              Container(
                width: 72,
                height: 72,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Color(0xFFEDE7FF),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  initials.isEmpty ? 'I' : initials,
                  style: GoogleFonts.urbanist(
                    color: purple,
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fullName.isEmpty ? 'Jivami Guest' : fullName,
                      style: GoogleFonts.urbanist(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: darkText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                    if (isHost) ...[
                      const SizedBox(height: 9),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEDE7FF),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Host',
                          style: GoogleFonts.inter(
                            color: purple,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 26),

        _sectionTitle('Your account'),

        const SizedBox(height: 10),

        _profileCard(
          children: [
            _infoRow(
              icon: Icons.person_outline_rounded,
              title: 'Name',
              value: fullName.isEmpty ? 'Not provided' : fullName,
            ),
            _divider(),
            _infoRow(
              icon: Icons.mail_outline_rounded,
              title: 'Email',
              value: email,
            ),
            if (phone.isNotEmpty) ...[
              _divider(),
              _infoRow(
                icon: Icons.phone_outlined,
                title: 'Phone',
                value: phone,
              ),
            ],
          ],
        ),

        const SizedBox(height: 26),

        _sectionTitle('Jivami'),

        const SizedBox(height: 10),

        _profileCard(
          children: [
            _actionRow(
              icon: Icons.favorite_border_rounded,
              title: 'Saved stays',
              subtitle: 'View homes you’ve saved',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SavedStaysScreen()),
                );
              },
            ),

            if (!isHost) ...[
              _divider(),
              _actionRow(
                icon: Icons.home_work_outlined,
                title: 'Become a host',
                subtitle: 'List your property on Jivami',
                loading: _becomingHost,
                onTap: _becomeHost,
              ),
            ] else ...[
              _divider(),
              _infoRow(
                icon: Icons.home_work_outlined,
                title: 'Hosting',
                value: 'Host account active',
              ),
            ],
          ],
        ),

        const SizedBox(height: 26),

        _sectionTitle('Account'),

        const SizedBox(height: 10),

        _profileCard(
          children: [
            _actionRow(
              icon: Icons.logout_rounded,
              title: 'Log out',
              subtitle: 'Sign out of your account',
              destructive: true,
              onTap: _logout,
            ),
          ],
        ),

        const SizedBox(height: 24),

        Center(
          child: Text(
            'Jivami',
            style: GoogleFonts.inter(
              color: Colors.black38,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: Colors.black54,
      ),
    );
  }

  Widget _profileCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(children: children),
    );
  }

  Widget _divider() {
    return const Divider(
      height: 1,
      indent: 58,
      endIndent: 16,
      color: Color(0xFFF0EEF4),
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      child: Row(
        children: [
          _iconBox(icon),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(fontSize: 13, color: Colors.black45),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: darkText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool destructive = false,
    bool loading = false,
  }) {
    final color = destructive ? Colors.redAccent : darkText;

    return InkWell(
      onTap: loading ? null : onTap,
      borderRadius: BorderRadius.circular(22),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            _iconBox(icon, color: destructive ? Colors.redAccent : purple),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Colors.black45,
                    ),
                  ),
                ],
              ),
            ),
            if (loading)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: purple),
              )
            else
              Icon(
                Icons.chevron_right_rounded,
                color: destructive ? Colors.redAccent : Colors.black26,
              ),
          ],
        ),
      ),
    );
  }

  Widget _iconBox(IconData icon, {Color color = purple}) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }
}
