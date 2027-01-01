import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

const navy = Color(0xFF123A83);
const royal = Color(0xFF2679D8);
const pale = Color(0xFFF3F7FD);
const boardUrl = 'https://www.biselahore.com/';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(SelfStudyWorld(prefs: prefs));
}

class StudyTask {
  StudyTask(this.title, {this.done = false});
  String title;
  bool done;
  Map<String, dynamic> toJson() => {'title': title, 'done': done};
  factory StudyTask.fromJson(Map<String, dynamic> json) =>
      StudyTask(json['title'] as String? ?? '', done: json['done'] as bool? ?? false);
}

class SelfStudyWorld extends StatefulWidget {
  const SelfStudyWorld({super.key, required this.prefs});
  final SharedPreferences prefs;
  @override
  State<SelfStudyWorld> createState() => _SelfStudyWorldState();
}

class _SelfStudyWorldState extends State<SelfStudyWorld> {
  late bool urdu = widget.prefs.getBool('urdu') ?? true;
  late List<StudyTask> tasks = _loadTasks();
  int tab = 0;
  List<StudyTask> _loadTasks() {
    final raw = widget.prefs.getString('tasks');
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List).map((e) => StudyTask.fromJson(Map<String, dynamic>.from(e))).toList();
    } catch (_) { return []; }
  }
  Future<void> saveTasks() async => widget.prefs.setString('tasks', jsonEncode(tasks.map((e) => e.toJson()).toList()));
  void setLanguage(bool value) { setState(() => urdu = value); widget.prefs.setBool('urdu', value); }
  String t(String en, String ur) => urdu ? ur : en;

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(urdu: urdu, onClass: (c) => setState(() { tab = 1; selectedClass = c; })),
      ClassesPage(urdu: urdu, selected: selectedClass),
      PlannerPage(urdu: urdu, tasks: tasks, onChanged: (v) { setState(() => tasks = v); saveTasks(); }),
      ResourcesPage(urdu: urdu),
    ];
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Self Study World',
      theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: royal), scaffoldBackgroundColor: pale, appBarTheme: const AppBarTheme(backgroundColor: navy, foregroundColor: Colors.white), cardTheme: CardThemeData(color: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)))),
      home: Directionality(textDirection: urdu ? TextDirection.rtl : TextDirection.ltr, child: Scaffold(
        appBar: AppBar(title: Row(children: [Image.asset('assets/app_logo.png', width: 38, height: 38, fit: BoxFit.cover), const SizedBox(width: 10), const Expanded(child: Text('Self Study World', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)))]), actions: [TextButton(onPressed: () => setLanguage(!urdu), child: Text(urdu ? 'English' : 'اردو', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))), const SizedBox(width: 4)]),
        body: IndexedStack(index: tab, children: pages),
        bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v), destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: t('Home', 'ہوم')),
          NavigationDestination(icon: const Icon(Icons.menu_book_outlined), selectedIcon: const Icon(Icons.menu_book), label: t('Classes', 'کلاسز')),
          NavigationDestination(icon: const Icon(Icons.event_note_outlined), selectedIcon: const Icon(Icons.event_note), label: t('Planner', 'پلانر')),
          NavigationDestination(icon: const Icon(Icons.folder_open_outlined), selectedIcon: const Icon(Icons.folder), label: t('Resources', 'مواد')),
        ]),
      )),
    );
  }
  String selectedClass = '10th Class';
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.urdu, required this.onClass});
  final bool urdu; final ValueChanged<String> onClass;
  String t(String en, String ur) => urdu ? ur : en;
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(gradient: const LinearGradient(colors: [navy, royal]), borderRadius: BorderRadius.circular(24)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t('LEARN • PRACTICE • SUCCEED', 'سیکھیں • مشق کریں • کامیاب ہوں'), style: const TextStyle(color: Colors.white70, letterSpacing: .6, fontSize: 11)), const SizedBox(height: 12), Text(t('Your study journey starts here.', 'آپ کے تعلیمی سفر کا آغاز یہاں سے'), style: const TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold)), const SizedBox(height: 8), Text(t('A study companion for Lahore Board students.', 'لاہور بورڈ کے طلبہ کے لیے ایک تعلیمی ساتھی'), style: const TextStyle(color: Colors.white70)), const SizedBox(height: 14), Align(alignment: AlignmentDirectional.centerEnd, child: Image.asset('assets/app_logo.png', width: 86, height: 86))])),
    const SizedBox(height: 20), SectionTitle(t('Choose your class', 'اپنی کلاس منتخب کریں')),
    GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 2, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.55, children: [
      ClassTile(title: t('9th Class', 'نویں جماعت'), subtitle: 'Matric Part I', icon: Icons.school, onTap: () => onClass('9th Class')),
      ClassTile(title: t('10th Class', 'دسویں جماعت'), subtitle: 'Matric Part II', icon: Icons.cast_for_education, onTap: () => onClass('10th Class')),
      ClassTile(title: t('1st Year', 'فرسٹ ایئر'), subtitle: 'Intermediate Part I', icon: Icons.auto_stories, onTap: () => onClass('1st Year')),
      ClassTile(title: t('2nd Year', 'سیکنڈ ایئر'), subtitle: 'Intermediate Part II', icon: Icons.workspace_premium, onTap: () => onClass('2nd Year')),
    ]),
    const SizedBox(height: 20), SectionTitle(t('Quick access', 'فوری رسائی')),
    FeatureTile(icon: Icons.campaign_outlined, title: t('Lahore Board Updates', 'لاہور بورڈ اپڈیٹس'), subtitle: t('Official notices and announcements', 'سرکاری نوٹس اور اعلانات')),
    FeatureTile(icon: Icons.calendar_month_outlined, title: t('Date Sheets & Results', 'ڈیٹ شیٹ اور نتائج'), subtitle: t('Check official board announcements', 'بورڈ کے سرکاری اعلانات دیکھیں')),
    FeatureTile(icon: Icons.picture_as_pdf_outlined, title: t('Syllabus & Smart Syllabus', 'نصاب اور اسمارٹ سلیبس'), subtitle: t('Open official board resources', 'بورڈ کے سرکاری تعلیمی مواد کو کھولیں')),
    const SizedBox(height: 8), Text(t('Official links open the BISE Lahore website. Confirm the latest syllabus and notices there.', 'سرکاری لنکس BISE لاہور کی ویب سائٹ کھولتے ہیں۔ تازہ نصاب اور نوٹس کی تصدیق وہاں سے کریں۔'), style: const TextStyle(fontSize: 12, color: Colors.black54)),
  ]);
}

class ClassesPage extends StatelessWidget {
  const ClassesPage({super.key, required this.urdu, required this.selected});
  final bool urdu; final String selected;
  @override Widget build(BuildContext context) {
    final subjects = urdu ? ['انگریزی', 'اردو', 'ریاضی', 'فزکس', 'کیمسٹری', 'بائیولوجی / کمپیوٹر', 'اسلامیات', 'پاکستان اسٹڈیز'] : ['English', 'Urdu', 'Mathematics', 'Physics', 'Chemistry', 'Biology / Computer', 'Islamiat', 'Pakistan Studies'];
    final classes = ['9th Class', '10th Class', '1st Year', '2nd Year'];
    return ListView(padding: const EdgeInsets.all(16), children: [Text(urdu ? 'کلاس اور مضامین' : 'Classes & Subjects', style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: navy)), const SizedBox(height: 8), Text(urdu ? 'اپنی کلاس منتخب کریں اور مضامین دیکھیں۔' : 'Choose a class and view the subject list.'), const SizedBox(height: 12), ...classes.map((c) => Card(child: ExpansionTile(initiallyExpanded: c == selected, leading: const Icon(Icons.menu_book, color: royal), title: Text(_className(c, urdu), style: const TextStyle(fontWeight: FontWeight.bold)), children: [Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), child: Wrap(spacing: 8, runSpacing: 8, children: subjects.map((s) => Chip(label: Text(s))).toList()))]))), const SizedBox(height: 8), Text(urdu ? 'نوٹ: مضامین گروپ اور موجودہ بورڈ اسکیم کے مطابق مختلف ہو سکتے ہیں۔ تازہ سرکاری نصاب ضرور چیک کریں۔' : 'Note: Subjects may vary by group and current board scheme. Always verify the latest official syllabus.', style: const TextStyle(fontSize: 12, color: Colors.black54))]);
  }
  String _className(String c, bool ur) => !ur ? c : {'9th Class':'نویں جماعت','10th Class':'دسویں جماعت','1st Year':'فرسٹ ایئر','2nd Year':'سیکنڈ ایئر'}[c]!;
}

class PlannerPage extends StatefulWidget {
  const PlannerPage({super.key, required this.urdu, required this.tasks, required this.onChanged});
  final bool urdu; final List<StudyTask> tasks; final ValueChanged<List<StudyTask>> onChanged;
  @override State<PlannerPage> createState() => _PlannerPageState();
}
class _PlannerPageState extends State<PlannerPage> {
  final controller = TextEditingController();
  @override void dispose() { controller.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) {
    final ur = widget.urdu;
    return ListView(padding: const EdgeInsets.all(16), children: [Text(ur ? 'میرا اسٹڈی پلانر' : 'My Study Planner', style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: navy)), const SizedBox(height: 8), Text(ur ? 'آج کے مطالعے کے کام شامل کریں۔' : 'Add the topics you want to study today.'), const SizedBox(height: 14), Row(children: [Expanded(child: TextField(controller: controller, textInputAction: TextInputAction.done, onSubmitted: (_) => add(), decoration: InputDecoration(hintText: ur ? 'مثلاً فزکس — باب 2' : 'e.g. Physics – Chapter 2', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))))), const SizedBox(width: 8), IconButton.filled(onPressed: add, icon: const Icon(Icons.add))]), const SizedBox(height: 12), if (widget.tasks.isEmpty) Card(child: Padding(padding: const EdgeInsets.all(18), child: Text(ur ? 'آپ کے اسٹڈی ٹاسک یہاں نظر آئیں گے۔' : 'Your study tasks will appear here.'))), ...widget.tasks.asMap().entries.map((e) => Card(child: CheckboxListTile(value: e.value.done, onChanged: (v) { final copy = [...widget.tasks]; copy[e.key].done = v ?? false; widget.onChanged(copy); }, title: Text(e.value.title, style: TextStyle(decoration: e.value.done ? TextDecoration.lineThrough : null)), secondary: IconButton(onPressed: () { final copy = [...widget.tasks]..removeAt(e.key); widget.onChanged(copy); }, icon: const Icon(Icons.delete_outline)))))]);
  }
  void add() { final value = controller.text.trim(); if (value.isEmpty) return; widget.onChanged([...widget.tasks, StudyTask(value)]); controller.clear(); }
}

class ResourcesPage extends StatelessWidget {
  const ResourcesPage({super.key, required this.urdu}); final bool urdu;
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [Text(urdu ? 'تعلیمی وسائل' : 'Study Resources', style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: navy)), const SizedBox(height: 12), FeatureTile(icon: Icons.account_balance, title: urdu ? 'BISE لاہور کی سرکاری ویب سائٹ' : 'BISE Lahore Official Website', subtitle: urdu ? 'نوٹس، ڈیٹ شیٹ، نتائج اور ڈاؤن لوڈز' : 'Notices, date sheets, results and downloads'), FeatureTile(icon: Icons.library_books_outlined, title: urdu ? 'پاسٹ پیپرز' : 'Past Papers', subtitle: urdu ? 'بورڈ کے دستیاب سرکاری مواد کو دیکھیں' : 'View available official board resources'), FeatureTile(icon: Icons.quiz_outlined, title: urdu ? 'MCQs اور پریکٹس' : 'MCQs & Practice', subtitle: urdu ? 'پریکٹس سوالات آئندہ مواد کی اپڈیٹ میں شامل ہوں گے' : 'Practice questions will be added in a future content update'), FeatureTile(icon: Icons.menu_book, title: urdu ? 'پیپر اسکیم اور سلیبس' : 'Paper Scheme & Syllabus', subtitle: urdu ? 'تازہ ترین سرکاری اسکیم کی تصدیق کریں' : 'Verify the latest official scheme'), const SizedBox(height: 8), Text(urdu ? 'اس ابتدائی ورژن میں بورڈ کے تازہ مواد کے لیے سرکاری ویب سائٹ کے لنکس دیے گئے ہیں۔' : 'This starter version links to the official website for current board material.', style: const TextStyle(fontSize: 12, color: Colors.black54))]);
}

class SectionTitle extends StatelessWidget { const SectionTitle(this.text, {super.key}); final String text; @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(text, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: navy))); }
class ClassTile extends StatelessWidget { const ClassTile({super.key, required this.title, required this.subtitle, required this.icon, required this.onTap}); final String title, subtitle; final IconData icon; final VoidCallback onTap; @override Widget build(BuildContext context) => Card(child: InkWell(borderRadius: BorderRadius.circular(18), onTap: onTap, child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, color: royal), const SizedBox(height: 6), Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), Text(subtitle, style: const TextStyle(fontSize: 10, color: Colors.black54))])))); }
class FeatureTile extends StatelessWidget { const FeatureTile({super.key, required this.icon, required this.title, required this.subtitle}); final IconData icon; final String title, subtitle; @override Widget build(BuildContext context) => Card(child: ListTile(leading: CircleAvatar(backgroundColor: const Color(0xFFE5F0FF), child: Icon(icon, color: royal)), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)), subtitle: Text(subtitle), trailing: const Icon(Icons.open_in_new, size: 18), onTap: () async { final uri = Uri.parse(boardUrl); await launchUrl(uri, mode: LaunchMode.externalApplication); })); }
