import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/ai_service.dart';
import '../services/profile_service.dart';
import '../theme.dart';
import 'profile_screen.dart';
import 'resume_screen.dart';

class HomeScreen extends StatefulWidget {
  /// Tells the main shell to switch to another tab.
  final void Function(int) onOpenTab;

  /// Is number ke badalne par Home apna data dobara load karta hai.
  final int refresh;

  const HomeScreen({super.key, required this.onOpenTab, this.refresh = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _profileService = ProfileService();

  String _name = '';
  String? _goalTitle;
  int? _goalMatch;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    // Naam foran dikhao (login ke waqt ka naam), phir profile se confirm.
    _name = _firstName(FirebaseAuth.instance.currentUser?.displayName);
    _load();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refresh != widget.refresh) _load();
  }

  String _firstName(String? full) {
    final s = (full ?? '').trim();
    if (s.isEmpty) return '';
    return s.split(RegExp(r'\s+')).first;
  }

  Future<void> _load() async {
    final p = await _profileService.loadProfile();
    if (!mounted) return;

    final title = AiService.goalTitleOf(p);
    int? match;
    if (title != null) {
      final careers = p?['careers'];
      if (careers is List) {
        for (final c in careers) {
          if (c is Map && c['title'] == title && c['match'] is num) {
            var v = (c['match'] as num).toInt();
            if (v < 0) v = 0;
            if (v > 100) v = 100;
            match = v;
          }
        }
      }
    }

    final profileName = _firstName(p?['name']?.toString());
    setState(() {
      if (profileName.isNotEmpty) _name = profileName;
      _goalTitle = title;
      _goalMatch = match;
      _loaded = true;
    });
  }

  Widget _tile(BuildContext context, IconData icon, String title,
      String subtitle, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: kLine),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                  color: kSoft, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: kPrimary),
            ),
            const Spacer(),
            Text(title,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            Text(subtitle, style: const TextStyle(color: kMuted, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  String _goalLine() {
    if (!_loaded) return 'Loading your goal...';
    if (_goalTitle == null) {
      return 'Open Careers to see the careers that fit you.';
    }
    if (_goalMatch == null) return 'Your goal: $_goalTitle';
    return 'Your goal: $_goalTitle · $_goalMatch% match';
  }

  @override
  Widget build(BuildContext context) {
    final hasGoal = _loaded && _goalTitle != null;
    final greeting = _name.isEmpty ? 'Hi there' : 'Hi $_name';

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
              color: kPrimary, borderRadius: BorderRadius.circular(26)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(greeting,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(_goalLine(),
                  style: const TextStyle(color: Colors.white, fontSize: 15)),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: () => widget.onOpenTab(hasGoal ? 2 : 1),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kAccent,
                  foregroundColor: const Color(0xFF2B1A00),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(hasGoal ? 'Continue roadmap' : 'Find my careers'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.25,
          children: [
            _tile(context, Icons.track_changes, 'Career matches',
                'Fit and skill gaps', () => widget.onOpenTab(1)),
            _tile(context, Icons.map_outlined, 'Roadmap',
                'Plan, resources, progress', () => widget.onOpenTab(2)),
            _tile(context, Icons.description_outlined, 'Resume',
                'Built from your facts', () async {
                  await Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const ResumeScreen()));
                  _load();
                }),
            _tile(context, Icons.mic_none, 'Interview prep', 'Real feedback',
                    () => widget.onOpenTab(3)),
            _tile(context, Icons.smart_toy_outlined, 'Ask career mate',
                'Questions anytime', () => widget.onOpenTab(4)),
            _tile(context, Icons.person_outline, 'My profile',
                'Edit your details', () async {
                  await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ProfileScreen(isEdit: true)));
                  _load();
                }),
          ],
        ),
      ],
    );
  }
}