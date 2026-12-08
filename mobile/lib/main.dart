import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

// Hidden owner signature: replace the base64 string with your own name's base64.
const _o = 'WU9VUl9OQU1F';
String _zw(String s) => utf8
    .encode(s)
    .map((b) => b.toRadixString(2).padLeft(8, '0').replaceAll('0', '\u200b').replaceAll('1', '\u200c'))
    .join('\u200d');
final String sig = _zw(utf8.decode(base64.decode(_o)));
final String brand = 'SmartTask-AI$sig';

const cA = Color(0xFF7C5CFF), cB = Color(0xFFFF5CA8), cC = Color(0xFF16D6C4), cD = Color(0xFFFFB84D);
final msg = GlobalKey<ScaffoldMessengerState>();
void toast(String m) => msg.currentState?.showSnackBar(SnackBar(content: Text(m), duration: const Duration(seconds: 2)));

class Task {
  String t, c;
  int imp, eff, due;
  bool done;
  Task(this.t, this.imp, this.eff, this.due, this.c, [this.done = false]);
  Map<String, dynamic> toJson() => {'t': t, 'c': c, 'imp': imp, 'eff': eff, 'due': due, 'done': done};
  static Task fromJson(Map<String, dynamic> j) =>
      Task(j['t'] as String, j['imp'] as int, j['eff'] as int, j['due'] as int, j['c'] as String, j['done'] == true);
}

class AppState extends ChangeNotifier {
  int energy = 2, xp = 0;
  bool dark = true;
  final log = <String>[];
  final prefs = <String, bool>{'n1': true, 'n2': true, 'n3': false};
  final cats = <String, Color>{'Work': cA, 'Health': cC, 'Study': cB, 'Home': cD};
  final notes = <List<dynamic>>[
    ['🔔', 'Report deadline in 6 hours', false],
    ['⚡', 'Peak focus time starts at 10:00', false],
    ['🏆', "You're close to the next level", true],
    ['🎙️', 'Voice command added 2 tasks', true],
  ];
  final tasks = <Task>[
    Task('Finish project report', 5, 3, 6, 'Work'),
    Task('Team meeting prep', 4, 1, 3, 'Work'),
    Task('Gym workout', 3, 2, 12, 'Health'),
    Task('Reply to emails', 2, 1, 8, 'Work', true),
    Task('Revise chapter 4', 4, 3, 20, 'Study'),
    Task('Plan next week', 3, 2, 30, 'Home'),
  ];
  static List<Task> _sample() => [
        Task('Finish project report', 5, 3, 6, 'Work'),
        Task('Team meeting prep', 4, 1, 3, 'Work'),
        Task('Gym workout', 3, 2, 12, 'Health'),
        Task('Reply to emails', 2, 1, 8, 'Work', true),
        Task('Revise chapter 4', 4, 3, 20, 'Study'),
        Task('Plan next week', 3, 2, 30, 'Home'),
      ];
  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString('smarttask_v1');
      if (raw == null) return;
      final d = jsonDecode(raw) as Map<String, dynamic>;
      tasks
        ..clear()
        ..addAll((d['tasks'] as List).map((e) => Task.fromJson(Map<String, dynamic>.from(e as Map))));
      energy = (d['energy'] as int?) ?? 2;
      xp = (d['xp'] as int?) ?? 0;
      dark = (d['dark'] as bool?) ?? true;
      log
        ..clear()
        ..addAll(List<String>.from((d['log'] as List?) ?? []));
    } catch (_) {}
  }
  Future<void> _save() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString('smarttask_v1', jsonEncode({'tasks': tasks.map((t) => t.toJson()).toList(), 'energy': energy, 'xp': xp, 'dark': dark, 'log': log}));
    } catch (_) {}
  }
  void reset() {
    tasks..clear()..addAll(_sample());
    energy = 2;
    xp = 0;
    log.clear();
    notifyListeners();
  }
  @override
  void notifyListeners() {
    super.notifyListeners();
    _save();
  }
  int score(Task x) => (x.imp * 14 + (30 - x.due).clamp(0, 30) * 1.2 + (4 - x.eff) * 3 + (energy - 2) * (x.eff - 2) * 6).round();
  List<Task> get sorted => [...tasks]..sort((a, b) => a.done != b.done ? (a.done ? 1 : -1) : score(b).compareTo(score(a)));
  void ping() => notifyListeners();
  void gain(int n) {
    final o = xp ~/ 100;
    xp += n;
    toast(xp ~/ 100 > o ? '🎉 Level up!' : '+$n XP');
    notifyListeners();
  }
  void toggle(Task x) {
    x.done = !x.done;
    if (x.done) { gain(10); } else { notifyListeners(); }
  }
  void add(String txt) {
    txt = txt.replaceFirst(RegExp(r'^(add|new|task|jodo|add karo)\s+', caseSensitive: false), '').trim();
    if (txt.isEmpty) return;
    final re = RegExp(r'urgent|jaldi|important', caseSensitive: false);
    final u = re.hasMatch(txt);
    final title = txt.replaceAll(re, '').trim();
    tasks.add(Task(title.isEmpty ? txt : title, u ? 5 : 3, 2, u ? 3 : 20, 'Work'));
    toast('Added: $txt');
    notifyListeners();
  }
}

final st = AppState();
final speech = stt.SpeechToText();
Future<void> listenTo(void Function(bool) on) async {
  if (speech.isListening) { await speech.stop(); on(false); return; }
  final ok = await speech.initialize();
  if (!ok) { toast('Mic not available'); return; }
  on(true);
  speech.listen(onResult: (r) {
    if (r.finalResult) { on(false); st.log.insert(0, r.recognizedWords); st.add(r.recognizedWords); }
  });
}

Color colFor(int s) => s >= 85 ? const Color(0xFFFF4D6D) : s >= 65 ? cD : cC;
String labFor(int s) => s >= 85 ? 'URGENT' : s >= 65 ? 'HIGH' : 'CHILL';
String fm(double n) { final h = n.floor(), m = ((n - h) * 60).round(); return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}'; }
TextStyle ts(double s, {FontWeight w = FontWeight.w400, Color? c}) => TextStyle(fontSize: s, fontWeight: w, color: c);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await st.load();
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) {
    ThemeData th(Brightness b) => ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: cA, brightness: b));
    return ListenableBuilder(
      listenable: st,
      builder: (_, __) => MaterialApp(
        title: brand,
        scaffoldMessengerKey: msg,
        debugShowCheckedModeBanner: false,
        theme: th(Brightness.light),
        darkTheme: th(Brightness.dark),
        themeMode: st.dark ? ThemeMode.dark : ThemeMode.light,
        home: const Login(),
      ),
    );
  }
}

// ---------- shared UI ----------
Widget fx(Widget w, int i) => TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 350 + (i > 6 ? 6 : i) * 80),
      curve: Curves.easeOutCubic,
      builder: (c, v, child) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, (1 - v) * 18), child: child)),
      child: w,
    );

Widget screen(BuildContext c, List<Widget> ch, {Widget? nav, bool back = false, String? title, String k = 'p'}) {
  final dark = Theme.of(c).brightness == Brightness.dark;
  return Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: dark ? [const Color(0xFF1B1245), const Color(0xFF0E0B24), const Color(0xFF0B3A44)] : [const Color(0xFFE6DEFF), const Color(0xFFFFE3F1), const Color(0xFFD5FFF8)],
      ),
    ),
    child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0, automaticallyImplyLeading: back,
        title: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(11), gradient: const LinearGradient(colors: [cA, cB]), boxShadow: [BoxShadow(color: cA.withValues(alpha: .4), blurRadius: 10)]),
            child: const Icon(Icons.check_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 10),
          ShaderMask(
            shaderCallback: (r) => const LinearGradient(colors: [cA, cB, cC]).createShader(r),
            child: Text(title ?? brand, style: ts(21, w: FontWeight.w800, c: Colors.white)),
          ),
        ]),
      ),
      bottomNavigationBar: nav,
      body: SafeArea(top: false, child: ListView(key: ValueKey(k), padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [for (int i = 0; i < ch.length; i++) fx(ch[i], i)])),
    ),
  );
}

Widget glass(String t, Widget child) => Builder(builder: (c) {
      final dark = Theme.of(c).brightness == Brightness.dark;
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: dark ? const Color(0x99201A46) : const Color(0xCCFFFFFF),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: cA.withValues(alpha: .25)),
          boxShadow: [BoxShadow(color: cA.withValues(alpha: .18), blurRadius: 28)],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (t.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(t.toUpperCase(), style: ts(12, w: FontWeight.w600, c: Colors.grey))),
          child,
        ]),
      );
    });

Widget h1(String t, String s) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t, style: ts(26, w: FontWeight.w800)), Text(s, style: ts(14, c: Colors.grey))]),
    );

Widget ring(double v, double size, Color col, {String? label}) => SizedBox(
      width: size, height: size,
      child: Stack(alignment: Alignment.center, children: [
        SizedBox.expand(child: CircularProgressIndicator(value: v, strokeWidth: 9, strokeCap: StrokeCap.round, color: col, backgroundColor: Colors.grey.withValues(alpha: .25))),
        Text(label ?? '${(v * 100).round()}%', style: ts(size / 4.2, w: FontWeight.w800)),
      ]),
    );

Widget taskTile(Task x) {
  final s = st.score(x), k = colFor(s);
  return Builder(
    builder: (ctx) => Opacity(
      opacity: x.done ? .5 : 1,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            color: k.withValues(alpha: .08),
            child: IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Container(width: 6, color: k),
                Expanded(
                  child: InkWell(
                    onTap: () => st.toggle(x),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(10, 8, 2, 8),
                      child: Row(children: [
                        Icon(x.done ? Icons.check_circle : Icons.circle_outlined, color: k),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(x.t, style: TextStyle(fontWeight: FontWeight.w600, decoration: x.done ? TextDecoration.lineThrough : null)),
                            Text(x.c, style: ts(12, c: Colors.grey)),
                          ]),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: k, borderRadius: BorderRadius.circular(99)),
                          child: Text('${labFor(s)} · $s', style: ts(10, w: FontWeight.w700, c: Colors.white)),
                        ),
                        IconButton(visualDensity: VisualDensity.compact, padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 34, minHeight: 34), icon: const Icon(Icons.edit_rounded, size: 19), onPressed: () => editTask(ctx, x)),
                        IconButton(visualDensity: VisualDensity.compact, padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 34, minHeight: 34), icon: const Icon(Icons.delete_rounded, size: 19, color: Color(0xFFFF4D6D)), onPressed: () => deleteTask(x)),
                      ]),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    ),
  );
}

void deleteTask(Task x) {
  final i = st.tasks.indexOf(x);
  st.tasks.remove(x);
  st.ping();
  msg.currentState?.clearSnackBars();
  msg.currentState?.showSnackBar(SnackBar(
    content: Text('Deleted: ${x.t}'),
    action: SnackBarAction(label: 'UNDO', onPressed: () { st.tasks.insert(i > st.tasks.length ? st.tasks.length : i, x); st.ping(); }),
  ));
}

void editTask(BuildContext ctx, Task x) {
  final c = TextEditingController(text: x.t);
  int imp = x.imp;
  String cat = x.c;
  showDialog(
    context: ctx,
    builder: (d) => StatefulBuilder(
      builder: (d2, setS) => AlertDialog(
        title: const Text('Edit task'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            TextField(controller: c, autofocus: true, decoration: InputDecoration(labelText: 'Title', border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)))),
            const SizedBox(height: 14),
            Text('Importance', style: ts(12, c: Colors.grey)),
            Wrap(spacing: 6, children: [for (int i = 1; i <= 5; i++) ChoiceChip(label: Text('$i'), selected: imp == i, onSelected: (_) => setS(() => imp = i))]),
            const SizedBox(height: 10),
            Text('Category', style: ts(12, c: Colors.grey)),
            Wrap(spacing: 6, children: [for (final k in st.cats.keys) ChoiceChip(label: Text(k), selected: cat == k, onSelected: (_) => setS(() => cat = k))]),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d2), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: cA, foregroundColor: Colors.white),
            onPressed: () {
              if (c.text.trim().isEmpty) return;
              x.t = c.text.trim();
              x.imp = imp;
              x.c = cat;
              st.ping();
              Navigator.pop(d2);
              toast('Task updated');
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
}

Widget hero() {
  final h = DateTime.now().hour;
  final g = h < 12 ? 'Good morning' : h < 17 ? 'Good afternoon' : 'Good evening';
  final p = st.tasks.where((x) => !x.done).toList();
  final u = p.where((x) => st.score(x) >= 85).length;
  final note = st.energy == 3
      ? "You're at peak energy: start with deep work!"
      : st.energy == 1
          ? 'Low energy today: knock out quick wins first.'
          : 'Start with your top task below.';
  final done = st.tasks.isEmpty ? 0 : (st.tasks.where((x) => x.done).length * 100 ~/ st.tasks.length);
  final urgentTxt = u > 0 ? ', $u urgent' : '';
  final plural = p.length == 1 ? '' : 's';
  final en = ['Low', 'Mid', 'High'][st.energy - 1];
  Widget chip(String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: .24), borderRadius: BorderRadius.circular(99)),
        child: Text(t, style: ts(12, w: FontWeight.w600, c: Colors.white)),
      );
  return Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(26),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [cA, cB, cC]),
      boxShadow: [BoxShadow(color: cA.withValues(alpha: .35), blurRadius: 28, offset: const Offset(0, 10))],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('$g 👋', style: ts(24, w: FontWeight.w800, c: Colors.white)),
      const SizedBox(height: 6),
      Text('You have ${p.length} pending task$plural$urgentTxt. $note', style: ts(14, c: Colors.white)),
      const SizedBox(height: 14),
      Wrap(spacing: 8, runSpacing: 8, children: [chip('🔥 6 day streak'), chip('⭐ Level ${st.xp ~/ 100 + 1}'), chip('🎯 $done% done'), chip('⚡ $en energy')]),
    ]),
  );
}

Widget tip() {
  final w = st.energy == 3 ? '09:00 – 12:00' : st.energy == 1 ? '16:00 – 18:00' : '10:00 – 12:00';
  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const SizedBox(height: 12),
    Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(colors: [cA.withValues(alpha: .15), cC.withValues(alpha: .15)]),
        border: Border.all(color: cA.withValues(alpha: .25)),
      ),
      child: Text('💡 AI tip: your best focus window is $w. Split big tasks into 25-minute Focus Orbit sessions.', style: ts(13)),
    ),
    const SizedBox(height: 12),
    Row(children: [
      for (int i = 0; i < 7; i++)
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              gradient: vals[i] >= 70 ? const LinearGradient(colors: [cC, cA]) : null,
              color: vals[i] >= 70 ? null : Colors.grey.withValues(alpha: .22),
            ),
            child: Text(days[i][0], style: ts(10, w: FontWeight.w700, c: vals[i] >= 70 ? Colors.white : Colors.grey)),
          ),
        ),
    ]),
    const SizedBox(height: 6),
    Text('Days above 70% focus this week', style: ts(12, c: Colors.grey)),
  ]);
}

List<Widget> blocks() {
  double h = 9;
  final out = <Widget>[];
  for (final x in st.sorted.where((e) => !e.done)) {
    final a = h, e = h + x.eff * .5 + .5, k = colFor(st.score(x));
    h = e + .25;
    out.add(Container(
      margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), gradient: LinearGradient(colors: [k, Color.lerp(k, Colors.black, .45)!])),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Expanded(child: Text(x.t, style: const TextStyle(color: Colors.white))),
        Text('${fm(a)} – ${fm(e)}', style: ts(12, c: Colors.white70)),
      ]),
    ));
  }
  return out.isEmpty ? [const Text('All done 🎉')] : out;
}

Widget energyBar() {
  const l = ['🔋 Low', '⚡ Mid', '🚀 High'];
  const tips = ['Easy wins first, hard tasks later', 'Balanced plan', 'Peak energy: deep work goes first!'];
  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [
      for (int i = 1; i <= 3; i++)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: st.energy == i ? cA : null, foregroundColor: st.energy == i ? Colors.white : null),
              onPressed: () { st.energy = i; st.ping(); },
              child: Text(l[i - 1], style: const TextStyle(fontSize: 12)),
            ),
          ),
        ),
    ]),
    const SizedBox(height: 8),
    Text(tips[st.energy - 1], style: ts(13, c: Colors.grey)),
  ]);
}

const tiers = ['Starter', 'Planner', 'Achiever', 'Focus Master', 'Legend'];
Widget levelCard() {
  final L = st.xp ~/ 100;
  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text('Lv ${L + 1} · ${tiers[L > 4 ? 4 : L]}', style: ts(22, w: FontWeight.w800)),
    const SizedBox(height: 8),
    ClipRRect(borderRadius: BorderRadius.circular(99), child: LinearProgressIndicator(value: (st.xp % 100) / 100, minHeight: 10, color: cC)),
    const SizedBox(height: 4),
    Text('${st.xp % 100} / 100 XP', style: ts(12, c: Colors.grey)),
  ]);
}

const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const vals = [62, 78, 55, 90, 72, 40, 84];
Widget bars() => SizedBox(
      height: 150,
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        for (int i = 0; i < 7; i++)
          Column(mainAxisAlignment: MainAxisAlignment.end, children: [
            Text('${vals[i]}', style: ts(11, w: FontWeight.w700)),
            const SizedBox(height: 4),
            Container(width: 28, height: vals[i] * 1.0, decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [cB, cA]))),
            const SizedBox(height: 4),
            Text(days[i], style: ts(11)),
          ]),
      ]),
    );

Widget statBox(String t, String v) => Expanded(child: glass(t, Text(v, style: ts(26, w: FontWeight.w800))));

// ---------- stateful widgets ----------
class AddBar extends StatefulWidget {
  const AddBar({super.key});
  @override
  State<AddBar> createState() => _AddBarState();
}
class _AddBarState extends State<AddBar> {
  final c = TextEditingController();
  bool on = false;
  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(child: TextField(controller: c, onSubmitted: (v) { st.add(v); c.clear(); }, decoration: InputDecoration(hintText: 'add meeting urgent', border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))))),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () => listenTo((v) { if (mounted) setState(() => on = v); }),
          child: CircleAvatar(radius: 24, backgroundColor: on ? cB : cC, child: Icon(on ? Icons.stop : Icons.mic, color: Colors.white)),
        ),
        IconButton(onPressed: () { st.add(c.text); c.clear(); }, icon: const Icon(Icons.add_circle, color: cA, size: 34)),
      ]);
}

class VoicePanel extends StatefulWidget {
  const VoicePanel({super.key});
  @override
  State<VoicePanel> createState() => _VoicePanelState();
}
class _VoicePanelState extends State<VoicePanel> {
  bool on = false;
  @override
  Widget build(BuildContext context) => Center(
        child: Column(children: [
          GestureDetector(
            onTap: () => listenTo((v) { if (mounted) setState(() => on = v); }),
            child: CircleAvatar(radius: 52, backgroundColor: on ? cB : cC, child: Icon(on ? Icons.stop : Icons.mic, size: 48, color: Colors.white)),
          ),
          const SizedBox(height: 10),
          Text(on ? 'Listening…' : 'Tap & say: "add meeting urgent"', style: ts(13, c: Colors.grey)),
        ]),
      );
}

class FocusPanel extends StatefulWidget {
  const FocusPanel({super.key});
  @override
  State<FocusPanel> createState() => _FocusPanelState();
}
class _FocusPanelState extends State<FocusPanel> {
  Timer? t;
  int left = 1500;
  void toggle() {
    if (t != null) { t!.cancel(); setState(() { t = null; left = 1500; }); return; }
    t = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => left--);
      if (left <= 0) { t!.cancel(); t = null; left = 1500; st.gain(25); }
    });
    setState(() {});
  }
  @override
  void dispose() { t?.cancel(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final m = (left ~/ 60).toString().padLeft(2, '0'), s = (left % 60).toString().padLeft(2, '0');
    return Center(
      child: Column(children: [
        ring(1 - left / 1500, 170, cC, label: '$m:$s'),
        const SizedBox(height: 16),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: cA, foregroundColor: Colors.white), onPressed: toggle, child: Text(t != null ? '⏹ Stop' : '▶ Start focus')),
      ]),
    );
  }
}

// ---------- 16 screens ----------
class Login extends StatelessWidget {
  const Login({super.key});
  @override
  Widget build(BuildContext c) => screen(c, [
        const SizedBox(height: 40),
        const Center(child: Text('🧠✨', style: TextStyle(fontSize: 54))),
        const SizedBox(height: 8),
        h1('Welcome back', 'Plan smarter. Focus deeper.'),
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Wrap(spacing: 8, runSpacing: 8, children: [for (final t in ['🎯 Smart priority', '⚡ Energy mode', '🎤 Voice']) Chip(label: Text(t, style: const TextStyle(fontSize: 12)))]),
        ),
        glass('Sign in', Column(children: [
          TextField(decoration: InputDecoration(labelText: 'Email', border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)))),
          const SizedBox(height: 10),
          TextField(obscureText: true, decoration: InputDecoration(labelText: 'Password', border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)))),
          const SizedBox(height: 14),
          SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: cA, foregroundColor: Colors.white, padding: const EdgeInsets.all(14)), onPressed: () => Navigator.pushReplacement(c, MaterialPageRoute(builder: (_) => const Shell())), child: const Text('Sign in'))),
          TextButton(onPressed: () => Navigator.push(c, MaterialPageRoute(builder: (_) => const Register())), child: const Text('New here? Create account')),
        ])),
      ]);
}

class Register extends StatelessWidget {
  const Register({super.key});
  @override
  Widget build(BuildContext c) => screen(c, [
        h1('Create account', 'Start free, upgrade anytime'),
        glass('Register', Column(children: [
          for (final l in ['Full name', 'Email']) Padding(padding: const EdgeInsets.only(bottom: 10), child: TextField(decoration: InputDecoration(labelText: l, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))))),
          TextField(obscureText: true, decoration: InputDecoration(labelText: 'Password', border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)))),
          const SizedBox(height: 14),
          SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: cB, foregroundColor: Colors.white, padding: const EdgeInsets.all(14)), onPressed: () => Navigator.pushAndRemoveUntil(c, MaterialPageRoute(builder: (_) => const Shell()), (r) => false), child: const Text('Get started'))),
        ])),
      ], back: true);
}

List<Widget> dashPage() {
  final d = st.tasks.where((x) => x.done).length, n = st.sorted.where((x) => !x.done).toList();
  return [
    hero(),
    glass('Focus Score', Row(children: [
      ring(d / st.tasks.length, 84, cC),
      const SizedBox(width: 16),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('$d/${st.tasks.length} done', style: ts(22, w: FontWeight.w800)),
        Text(n.isEmpty ? 'All done 🎉' : 'Next: ${n.first.t}'),
        Text('🔥 6 day streak', style: ts(12, c: Colors.grey)),
      ])),
    ])),
    glass('Energy Mode', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [energyBar(), tip()])),
    glass('Level', levelCard()),
    glass('Top Tasks', Column(children: st.sorted.take(4).map(taskTile).toList())),
    glass('Time Blocks', Column(children: blocks())),
    glass('Weekly Productivity', bars()),
  ];
}

List<Widget> tasksPage() => [h1('Tasks', 'Sorted by AI priority score'), glass('Add task', const AddBar()), glass('All tasks', Column(children: st.sorted.map(taskTile).toList()))];
List<Widget> plannerPage() => [h1('Planner', 'Auto time blocks for your energy'), glass('Energy Mode', energyBar()), glass('Your day', Column(children: blocks()))];
List<Widget> voicePage() => [
      h1('Voice Assistant', 'Speak to add tasks hands-free'),
      glass('Tap & speak', const VoicePanel()),
      glass('What I heard', st.log.isEmpty ? Text('Nothing yet', style: ts(13, c: Colors.grey)) : Column(children: st.log.map((e) => ListTile(dense: true, leading: const Text('🗣️'), title: Text(e))).toList())),
      glass('Commands', const Text('• add <task>\n• add <task> urgent → top priority\n• jodo <task> (Hinglish works)')),
    ];

List<Widget> calendarPage() {
  final d = DateTime.now(), off = DateTime(d.year, d.month, 1).weekday % 7, n = DateTime(d.year, d.month + 1, 0).day;
  final cells = <Widget>[
    for (final h in ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa']) Center(child: Text(h, style: ts(12, c: Colors.grey))),
    for (int i = 0; i < off; i++) const SizedBox(),
    for (int i = 1; i <= n; i++)
      Container(
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), gradient: i == d.day ? const LinearGradient(colors: [cA, cB]) : null, border: i == d.day ? null : Border.all(color: cA.withValues(alpha: .2))),
        child: Center(child: Text('$i', style: ts(13, w: i == d.day ? FontWeight.w800 : FontWeight.w400, c: i == d.day ? Colors.white : null))),
      ),
  ];
  return [h1('Calendar', '${d.month}/${d.year}'), glass('Month view', GridView.count(crossAxisCount: 7, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), children: cells))];
}

List<Widget> focusPage() => [h1('Focus Orbit', '25 minutes of deep work = +25 XP'), glass('Timer', const FocusPanel()), glass('Level', levelCard())];

List<Widget> analyticsPage() {
  final t = st.tasks.length;
  return [
    h1('Analytics', 'How productive were you?'),
    glass('Weekly productivity', bars()),
    Row(children: [statBox('Avg', '${vals.reduce((a, b) => a + b) ~/ 7}%'), const SizedBox(width: 10), statBox('Best', 'Thu'), const SizedBox(width: 10), statBox('Focus', '18h')]),
    glass('By category', Column(children: st.cats.entries.map((e) {
      final n = st.tasks.where((x) => x.c == e.key).length;
      return Padding(padding: const EdgeInsets.only(bottom: 10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${e.key} · $n', style: ts(13, w: FontWeight.w600)),
        const SizedBox(height: 4),
        ClipRRect(borderRadius: BorderRadius.circular(99), child: LinearProgressIndicator(value: n / t, minHeight: 10, color: e.value, backgroundColor: Colors.grey.withValues(alpha: .2))),
      ]));
    }).toList())),
  ];
}

List<Widget> catsPage() => [
      h1('Categories', 'Group your tasks'),
      for (final e in st.cats.entries)
        glass(e.key, Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${st.tasks.where((x) => x.c == e.key).length} tasks', style: ts(22, w: FontWeight.w800, c: e.value)),
          Text(st.tasks.where((x) => x.c == e.key).map((x) => x.t).join(', '), style: ts(13, c: Colors.grey)),
        ])),
    ];

List<Widget> alertsPage() => [
      h1('Notifications', 'Smart reminders'),
      glass('Inbox', Column(children: [
        for (final n in st.notes)
          ListTile(
            leading: Text(n[0] as String, style: const TextStyle(fontSize: 24)),
            title: Text(n[1] as String, style: TextStyle(fontWeight: (n[2] as bool) ? FontWeight.w400 : FontWeight.w700)),
            trailing: (n[2] as bool) ? null : TextButton(onPressed: () { n[2] = true; st.ping(); }, child: const Text('Read')),
          ),
      ])),
    ];

List<Widget> badgesPage() {
  const b = [['🌱', 'First Step', 10], ['🔥', 'On Fire', 50], ['⚡', 'Energy Pro', 100], ['🪐', 'Orbit Master', 200], ['🏆', 'Champion', 300], ['👑', 'Legend', 500]];
  return [
    h1('Achievements', 'Earn XP to unlock badges'),
    Wrap(spacing: 10, runSpacing: 10, children: [
      for (final x in b)
        Opacity(
          opacity: st.xp >= (x[2] as int) ? 1 : .3,
          child: SizedBox(width: 104, child: glass('', Column(children: [Text(x[0] as String, style: const TextStyle(fontSize: 34)), Text(x[1] as String, style: ts(12, w: FontWeight.w700), textAlign: TextAlign.center), Text('${x[2]} XP', style: ts(11, c: Colors.grey))]))),
        ),
    ]),
    glass('Progress', levelCard()),
  ];
}

List<Widget> plansPage() => [
      h1('Plans', 'Choose what fits you'),
      for (final p in [['Free', '₹0', '5 tasks/day · basic AI'], ['Pro', '₹199 / mo', 'Unlimited · Energy AI · voice · analytics'], ['Team', '₹499 / mo', 'Everything in Pro · shared planner · 10 members']])
        glass(p[0], Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(p[1], style: ts(26, w: FontWeight.w800, c: p[0] == 'Pro' ? cA : null)),
          Text(p[2], style: ts(13, c: Colors.grey)),
          const SizedBox(height: 10),
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: p[0] == 'Pro' ? cA : null, foregroundColor: p[0] == 'Pro' ? Colors.white : null), onPressed: () => toast('${p[0]} selected (demo)'), child: Text(p[0] == 'Free' ? 'Current plan' : 'Choose')),
        ])),
    ];

List<Widget> profilePage() => [
      h1('Profile', 'Your account'),
      glass('', Center(child: Column(children: [const Text('🧑‍🚀', style: TextStyle(fontSize: 64)), Text('SmartTask Member', style: ts(18, w: FontWeight.w700)), Text('Free plan', style: ts(13, c: Colors.grey))]))),
      glass('Stats', Column(children: [
        for (final r in [['Level', '${st.xp ~/ 100 + 1}'], ['XP', '${st.xp}'], ['Tasks done', '${st.tasks.where((x) => x.done).length}'], ['Streak', '🔥 6 days']])
          ListTile(dense: true, title: Text(r[0]), trailing: Text(r[1], style: ts(15, w: FontWeight.w700))),
      ])),
    ];

List<Widget> prefsPage() => [
      h1('Settings', 'Make it yours'),
      glass('Preferences', Column(children: [
        SwitchListTile(title: const Text('Dark theme'), value: st.dark, onChanged: (v) { st.dark = v; st.ping(); }),
        SwitchListTile(title: const Text('Deadline alerts'), value: st.prefs['n1']!, onChanged: (v) { st.prefs['n1'] = v; st.ping(); }),
        SwitchListTile(title: const Text('Focus reminders'), value: st.prefs['n2']!, onChanged: (v) { st.prefs['n2'] = v; st.ping(); }),
        SwitchListTile(title: const Text('Weekly report email'), value: st.prefs['n3']!, onChanged: (v) { st.prefs['n3'] = v; st.ping(); }),
        ListTile(title: const Text('Reset all saved data'), trailing: OutlinedButton(onPressed: () { st.reset(); toast('Data reset'); }, child: const Text('Reset'))),
      ])),
    ];

List<Widget> helpPage() => [
      h1('Help', 'Quick answers'),
      glass('FAQ', Column(children: [
        for (final f in [
          ['How is priority decided?', 'Score = importance, deadline urgency, effort and your energy level.'],
          ['How does voice work?', "Tap the mic and say 'add report urgent'."],
          ['What is Energy Mode?', 'Hard tasks go first when energy is high, easy ones when low.'],
          ['How do I earn XP?', '+10 per task, +25 per focus session.'],
        ])
          ExpansionTile(title: Text(f[0]), children: [Padding(padding: const EdgeInsets.all(12), child: Text(f[1]))]),
      ])),
    ];

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int i = 0;
  void open(String t, List<Widget> Function() b) => Navigator.push(context, MaterialPageRoute(builder: (c) => ListenableBuilder(listenable: st, builder: (c2, _) => screen(c2, b(), back: true))));

  List<Widget> morePage() {
    final items = <List<dynamic>>[
      ['📅', 'Calendar', calendarPage], ['🪐', 'Focus Orbit', focusPage], ['📊', 'Analytics', analyticsPage], ['🗂️', 'Categories', catsPage],
      ['🔔', 'Notifications', alertsPage], ['🏆', 'Achievements', badgesPage], ['💎', 'Plans', plansPage], ['🧑‍🚀', 'Profile', profilePage],
      ['⚙️', 'Settings', prefsPage], ['❓', 'Help', helpPage],
    ];
    return [
      h1('More', 'Everything in SmartTask-AI'),
      Wrap(spacing: 10, runSpacing: 10, children: [
        for (final x in items)
          InkWell(
            onTap: () => open(x[1] as String, x[2] as List<Widget> Function()),
            child: SizedBox(width: 104, child: glass('', Column(children: [Text(x[0] as String, style: const TextStyle(fontSize: 30)), const SizedBox(height: 4), Text(x[1] as String, style: ts(12, w: FontWeight.w600), textAlign: TextAlign.center)]))),
          ),
      ]),
      OutlinedButton(onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Login())), child: const Text('Log out')),
    ];
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: st,
        builder: (c, _) {
          final pages = [dashPage, tasksPage, plannerPage, voicePage, morePage];
          return screen(
            c, pages[i](), k: 'tab$i',
            nav: NavigationBar(
              selectedIndex: i,
              onDestinationSelected: (v) => setState(() => i = v),
              destinations: const [
                NavigationDestination(icon: Icon(Icons.dashboard_rounded), label: 'Home'),
                NavigationDestination(icon: Icon(Icons.check_circle_rounded), label: 'Tasks'),
                NavigationDestination(icon: Icon(Icons.view_timeline_rounded), label: 'Planner'),
                NavigationDestination(icon: Icon(Icons.mic_rounded), label: 'Voice'),
                NavigationDestination(icon: Icon(Icons.apps_rounded), label: 'More'),
              ],
            ),
          );
        },
      );
}
