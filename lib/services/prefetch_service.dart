import 'ai_service.dart';
import 'profile_service.dart';

// Quiz ke baad agli screens ka data background mein bana leta hai,
// taake user ko tab kholne par wait na karna pare.
class PrefetchService {
  static Future<void>? _careers;
  static Future<void>? _roadmap;
  static Future<void>? _interview;

  // Screens ye call karti hain: agar kaam chal raha ho to us ke khatam
  // hone ka intezar (naye AI call ki jagah).
  static Future<void> waitCareers() async {
    final j = _careers;
    if (j != null) await j;
  }

  static Future<void> waitRoadmap() async {
    final j = _roadmap;
    if (j != null) await j;
  }

  static Future<void> waitInterview() async {
    final j = _interview;
    if (j != null) await j;
  }

  // Quiz ka result save hone ke baad chalayein.
  static void startAfterQuiz() {
    final ai = AiService();
    final ps = ProfileService();

    _careers = () async {
      try {
        final p = await ps.loadProfile();
        final saved = p?['careers'];
        if (saved is List && saved.isNotEmpty) return;
        final raw = await ai.getCareers();
        if (raw != null && raw.isNotEmpty) {
          await ps.saveProfile({'careers': raw});
        }
      } catch (_) {}
    }();

    _roadmap = () async {
      await _careers;
      try {
        final p = await ps.loadProfile();
        final goal = AiService.goalTitleOf(p);
        if (goal == null) return;
        final saved = p?['roadmap'];
        if (saved is List && saved.isNotEmpty && p?['roadmapFor'] == goal) {
          return;
        }
        final raw = await ai.getRoadmap();
        if (raw != null && raw.isNotEmpty) {
          await ps.saveProfile({
            'roadmap': raw,
            'roadmapFor': goal,
            'roadmapDone': <int>[],
          });
        }
      } catch (_) {}
    }();

    _interview = () async {
      await _roadmap;
      try {
        final p = await ps.loadProfile();
        final goal = AiService.goalTitleOf(p);
        if (goal == null) return;
        final saved = p?['interviewQuestions'];
        if (saved is List && saved.length >= 2 && p?['interviewFor'] == goal) {
          return;
        }
        final q = await ai.getInterviewQuestions();
        if (q != null && q.isNotEmpty) {
          await ps.saveProfile({
            'interviewQuestions': q,
            'interviewFor': goal,
            'interviewScores': List.filled(q.length, -1),
            'interviewHistory': q,
          });
        }
      } catch (_) {}
    }();
  }
}