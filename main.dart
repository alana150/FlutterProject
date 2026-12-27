import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

final Color accent = Color(0xFFFADFAD);
final Color searchFieldColor = Color(0xFF0A214C);

final ValueNotifier<String> userNameNotifier = ValueNotifier('Путешественник');
final ValueNotifier<bool> darkThemeNotifier = ValueNotifier(true);

Color bgTop = Color(0xFF8487A2);
Color bgBottom = Color(0xFF5D6284);

class CategoryModel {
  final String name;
  final Color color;

  const CategoryModel({required this.name, required this.color});
}

final ValueNotifier<List<CategoryModel>> categoriesNotifier = ValueNotifier([
  CategoryModel(name: 'Горы', color: Color(0xFF8E7BB8)),
  CategoryModel(name: 'Природа', color: Color(0xFF4CAF7A)),
  CategoryModel(name: 'Город', color: Color(0xFF4A90D9)),
]);

final ValueNotifier<List<PlanModel>> plansNotifier = ValueNotifier([
  PlanModel(
    title: 'Поездка в Цей',
    date: '12.07.2025',
    category: 'Горы',
    description: 'Подняться к леднику.',
    isDone: false,
  ),
  PlanModel(
    title: 'Голубые горы',
    date: '20.08.2025',
    category: 'Горы',
    description: 'Сфотографировать Эхо Поинт.',
    isDone: false,
  ),
  PlanModel(
    title: 'Рисовые террасы',
    date: '05.09.2025',
    category: 'Природа',
    description: 'Посмотреть террасы в тумане.',
    isDone: true,
  ),
  PlanModel(
    title: 'Водопад Гюзель',
    date: '15.10.2025',
    category: 'Природа',
    description: 'Искупаться в горной реке.',
    isDone: false,
  ),
  PlanModel(
    title: 'Ночной Владикавказ',
    date: '03.11.2025',
    category: 'Город',
    description: 'Прогулка по набережной.',
    isDone: false,
  ),
]);

const List<BottomBarModel> navItems = [
  BottomBarModel(icon: Icons.explore_outlined, label: 'План'),
  BottomBarModel(icon: Icons.favorite_border, label: 'Избранное'),
  BottomBarModel(icon: Icons.check_circle_outline, label: 'Готово'),
  BottomBarModel(icon: Icons.account_circle_outlined, label: 'Профиль'),
];

void main() {
  runApp(
    MaterialApp(
      title: 'Планер',
      debugShowCheckedModeBanner: false,
      home: SplashPage(),
    ),
  );
}

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _goToHomeAfterDelay();
  }

  Future<void> _goToHomeAfterDelay() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    Navigator.of(context)
        .pushReplacement(MaterialPageRoute(builder: (_) => HomePage()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: accent,
      body: Stack(
        children: [
          Align(
            alignment: Alignment.center,
            child: Icon(Icons.event_note, color: bgTop, size: 80),
          ),
          Align(
            alignment: Alignment.center,
            child: SizedBox(
              width: 160,
              height: 160,
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(bgTop),
                strokeWidth: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length && i < 8; i++) {
      if (i == 2 || i == 4) buffer.write('.');
      buffer.write(digits[i]);
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

bool isValidDate(String s) {
  final parts = s.split('.');
  if (parts.length != 3) return false;
  if (parts[0].length != 2 || parts[1].length != 2 || parts[2].length != 4) {
    return false;
  }
  final d = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  final y = int.tryParse(parts[2]);
  if (d == null || m == null || y == null) return false;
  if (m < 1 || m > 12) return false;
  if (d < 1 || d > 31) return false;
  if (y < 1900 || y > 2100) return false;
  return true;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _searchQuery = '';
  int _selectedTab = 0;
  int _sortMode = 0;

  List<PlanModel> _filteredPlans(List<PlanModel> all) {
    List<PlanModel> result;
    if (_selectedTab == 1) {
      result = all.where((p) => p.isFavorite).toList();
    } else if (_selectedTab == 2) {
      result = all.where((p) => p.isDone).toList();
    } else {
      result = all;
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result
          .where(
            (p) =>
                p.title.toLowerCase().contains(q) ||
                p.category.toLowerCase().contains(q),
          )
          .toList();
    }
    if (_sortMode == 1) {
      result = List.from(result)
        ..sort((a, b) => a.isDone == b.isDone ? 0 : (a.isDone ? 1 : -1));
    } else if (_sortMode == 2) {
      result = List.from(result)..sort((a, b) => a.title.compareTo(b.title));
    }
    return result;
  }

  void _deletePlan(PlanModel model) {
    final updated = List<PlanModel>.from(plansNotifier.value)
      ..removeWhere((p) => p.title == model.title);
    plansNotifier.value = updated;
  }

  Color _categoryColor(String name) {
    for (final c in categoriesNotifier.value) {
      if (c.name == name) return c.color;
    }
    return accent;
  }

  void _addCategoryDialog(ValueChanged<String> onPicked) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: bgTop,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'Новая категория',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: TextField(
            controller: ctrl,
            autofocus: true,
            style: TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Название',
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
              filled: true,
              fillColor: searchFieldColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Отмена', style: TextStyle(color: Colors.white70)),
            ),
            TextButton(
              onPressed: () {
                final name = ctrl.text.trim();
                if (name.isEmpty) return;
                if (!categoriesNotifier.value.any((c) => c.name == name)) {
                  final palette = [
                    Color(0xFFE07A5F),
                    Color(0xFF3D8B8B),
                    Color(0xFFD4A017),
                    Color(0xFF9B59B6),
                    Color(0xFF2ECC71),
                    Color(0xFFE84393),
                  ];
                  final color =
                      palette[categoriesNotifier.value.length % palette.length];
                  categoriesNotifier.value = [
                    ...categoriesNotifier.value,
                    CategoryModel(name: name, color: color),
                  ];
                }
                Navigator.pop(ctx);
                onPicked(name);
              },
              child: Text(
                'Добавить',
                style: TextStyle(color: accent, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  void _addPlan() {
    final titleCtrl = TextEditingController();
    final dateCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String category = categoriesNotifier.value.first.name;
    String? dateError;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: bgTop,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final cats = categoriesNotifier.value;
            return Padding(
              padding: EdgeInsets.only(
                left: 25,
                right: 25,
                top: 25,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 25,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Новый план',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 15),
                  _sheetField(titleCtrl, 'Название'),
                  SizedBox(height: 10),
                  TextField(
                    controller: dateCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [DateInputFormatter()],
                    style: TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'ДД.ММ.ГГГГ',
                      hintStyle: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                      ),
                      errorText: dateError,
                      errorStyle: TextStyle(color: Colors.redAccent),
                      filled: true,
                      fillColor: searchFieldColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  _sheetField(descCtrl, 'Описание'),
                  SizedBox(height: 15),
                  Text(
                    'Категория',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      ...cats.map((c) {
                        final sel = category == c.name;
                        return GestureDetector(
                          onTap: () => setSheetState(() => category = c.name),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: sel
                                  ? c.color
                                  : c.color.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: c.color,
                                width: sel ? 2 : 1,
                              ),
                            ),
                            child: Text(
                              c.name,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: sel
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        );
                      }),
                      GestureDetector(
                        onTap: () => _addCategoryDialog((name) {
                          setSheetState(() => category = name);
                        }),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: accent.withValues(alpha: 0.6),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add, color: accent, size: 18),
                              SizedBox(width: 4),
                              Text(
                                'Ещё',
                                style: TextStyle(
                                  color: accent,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: Colors.black,
                        padding: EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      onPressed: () {
                        if (titleCtrl.text.trim().isEmpty) return;
                        final date = dateCtrl.text.trim().isEmpty
                            ? '01.01.2025'
                            : dateCtrl.text.trim();
                        if (!isValidDate(date)) {
                          setSheetState(() {
                            dateError = 'Формат ДД.ММ.ГГГГ';
                          });
                          return;
                        }
                        final newPlan = PlanModel(
                          title: titleCtrl.text.trim(),
                          date: date,
                          category: category,
                          description: descCtrl.text.trim().isEmpty
                              ? 'Описание не добавлено.'
                              : descCtrl.text.trim(),
                        );
                        plansNotifier.value = [...plansNotifier.value, newPlan];
                        Navigator.pop(ctx);
                      },
                      child: Text(
                        'Добавить',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _sheetField(TextEditingController ctrl, String hint) {
    return TextField(
      controller: ctrl,
      style: TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
        filled: true,
        fillColor: searchFieldColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  void _showSortSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: bgTop,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (ctx) {
        final options = ['По умолчанию', 'Сначала активные', 'По названию'];
        return Padding(
          padding: EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Сортировка',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 15),
              ...List.generate(options.length, (i) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    options[i],
                    style: TextStyle(
                      color: _sortMode == i ? accent : Colors.white,
                      fontWeight: _sortMode == i
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  trailing: _sortMode == i
                      ? Icon(Icons.check, color: accent)
                      : null,
                  onTap: () {
                    setState(() => _sortMode = i);
                    Navigator.pop(ctx);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: darkThemeNotifier,
      builder: (context, isDark, _) {
        bgTop = isDark ? Color(0xFF8487A2) : Color(0xFFB7A8D6);
        bgBottom = isDark ? Color(0xFF5D6284) : Color(0xFF8E7BB8);
        return Scaffold(
          appBar: AppBar(
            elevation: 0,
            backgroundColor: bgTop,
            iconTheme: IconThemeData(color: accent),
            title: Center(child: Icon(Icons.event_note, color: accent)),
            actions: [
              IconButton(
                icon: Icon(Icons.sort, color: accent),
                onPressed: _showSortSheet,
              ),
            ],
          ),
          floatingActionButton: Padding(
            padding: EdgeInsets.only(bottom: 75),
            child: FloatingActionButton(
              backgroundColor: accent,
              foregroundColor: Colors.black,
              onPressed: _addPlan,
              child: Icon(Icons.add),
            ),
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [bgTop, bgBottom],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: ValueListenableBuilder<List<PlanModel>>(
                        valueListenable: plansNotifier,
                        builder: (context, all, _) {
                          if (_selectedTab == 3) {
                            return ProfileWidget(plans: all);
                          }
                          final filtered = _filteredPlans(all);
                          final total = all.length;
                          final done = all.where((p) => p.isDone).length;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              HeaderWidget(
                                total: total,
                                done: done,
                                searchQuery: _searchQuery,
                                onSearch: (v) =>
                                    setState(() => _searchQuery = v),
                              ),
                              Expanded(
                                child: filtered.isEmpty
                                    ? _EmptyState(tab: _selectedTab)
                                    : PlanListView(
                                        plans: filtered,
                                        onDelete: _deletePlan,
                                        colorOf: _categoryColor,
                                      ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    ValueListenableBuilder<List<PlanModel>>(
                      valueListenable: plansNotifier,
                      builder: (context, all, _) {
                        return BottomBarWidget(
                          selected: _selectedTab,
                          onSelect: (i) => setState(() => _selectedTab = i),
                          counts: [
                            all.length,
                            all.where((p) => p.isFavorite).length,
                            all.where((p) => p.isDone).length,
                            0,
                          ],
                        );
                      },
                    ),
                  ],
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  height: 200,
                  child: IgnorePointer(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            accent.withValues(alpha: 0.35),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  final int tab;

  const _EmptyState({required this.tab});

  @override
  Widget build(BuildContext context) {
    final texts = [
      'Планов пока нет',
      'В избранном пусто',
      'Ничего не выполнено',
      '',
    ];
    final icons = [
      Icons.explore_off,
      Icons.favorite_border,
      Icons.check_circle_outline,
      Icons.person,
    ];
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icons[tab],
            color: Colors.white.withValues(alpha: 0.4),
            size: 60,
          ),
          SizedBox(height: 10),
          Text(
            texts[tab],
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

class HeaderWidget extends StatelessWidget {
  final int total;
  final int done;
  final String searchQuery;
  final ValueChanged<String> onSearch;

  const HeaderWidget({
    super.key,
    required this.total,
    required this.done,
    required this.searchQuery,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 30, left: 30, right: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Твои планы',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 5),
              Text(
                '$done из $total выполнено',
                style: TextStyle(color: accent, fontSize: 14),
              ),
              SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: total == 0 ? 0 : done / total,
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(accent),
                  minHeight: 8,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.only(left: 30, right: 30),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(50),
              color: searchFieldColor,
            ),
            margin: EdgeInsets.only(top: 20, bottom: 20),
            child: TextField(
              onChanged: onSearch,
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                icon: Icon(Icons.search, color: Colors.grey),
                hintText: 'Поиск',
                hintStyle: TextStyle(color: Colors.grey),
                border: InputBorder.none,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class PlanListView extends StatelessWidget {
  final List<PlanModel> plans;
  final ValueChanged<PlanModel> onDelete;
  final Color Function(String) colorOf;

  const PlanListView({
    super.key,
    required this.plans,
    required this.onDelete,
    required this.colorOf,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.only(left: 20, right: 20, bottom: 80),
      itemCount: plans.length,
      itemBuilder: (context, index) {
        final currentPlan = plans[index];
        return Dismissible(
          key: ValueKey(currentPlan.title + index.toString()),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: EdgeInsets.only(right: 25),
            margin: EdgeInsets.only(bottom: 15),
            decoration: BoxDecoration(
              color: Colors.redAccent.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (_) {
            onDelete(currentPlan);
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text('План удалён')));
          },
          child: _AnimatedCard(
            index: index,
            child: PlanCard(
              planModel: currentPlan,
              catColor: colorOf(currentPlan.category),
            ),
          ),
        );
      },
    );
  }
}

class _AnimatedCard extends StatefulWidget {
  final int index;
  final Widget child;

  const _AnimatedCard({required this.index, required this.child});

  @override
  State<_AnimatedCard> createState() => _AnimatedCardState();
}

class _AnimatedCardState extends State<_AnimatedCard> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 40 * widget.index), () {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _visible ? 1 : 0,
      duration: Duration(milliseconds: 250),
      child: AnimatedSlide(
        offset: _visible ? Offset.zero : Offset(0, 0.15),
        duration: Duration(milliseconds: 250),
        child: widget.child,
      ),
    );
  }
}

class PlanCard extends StatelessWidget {
  final PlanModel planModel;
  final Color catColor;

  const PlanCard({super.key, required this.planModel, required this.catColor});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => DetailsPage(selectedModel: planModel),
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 15),
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Icon(
              planModel.isDone
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              color: planModel.isDone
                  ? accent
                  : Colors.white.withValues(alpha: 0.5),
              size: 30,
            ),
            SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    planModel.title,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 5),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: catColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 6),
                      Text(
                        '${planModel.category} · ${planModel.date}',
                        style: TextStyle(color: accent, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(
              planModel.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: planModel.isFavorite
                  ? accent
                  : Colors.white.withValues(alpha: 0.5),
            ),
            SizedBox(width: 5),
            Icon(
              Icons.chevron_right,
              color: Colors.white.withValues(alpha: 0.5),
            ),
          ],
        ),
      ),
    );
  }
}

class BottomBarWidget extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onSelect;
  final List<int> counts;

  const BottomBarWidget({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.counts,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(top: 10, bottom: 20, left: 20, right: 80),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(navItems.length, (index) {
          final item = navItems[index];
          final isSel = index == selected;
          final count = counts[index];
          return GestureDetector(
            onTap: () => onSelect(index),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(item.icon, color: isSel ? accent : Colors.grey, size: 28),
                if (count > 0)
                  Positioned(
                    right: -8,
                    top: -6,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$count',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class ProfileWidget extends StatelessWidget {
  final List<PlanModel> plans;

  const ProfileWidget({super.key, required this.plans});

  void _editName(BuildContext context) {
    final ctrl = TextEditingController(text: userNameNotifier.value);
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: bgTop,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'Имя профиля',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: TextField(
            controller: ctrl,
            autofocus: true,
            style: TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Введите имя',
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
              filled: true,
              fillColor: searchFieldColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Отмена', style: TextStyle(color: Colors.white70)),
            ),
            TextButton(
              onPressed: () {
                final v = ctrl.text.trim();
                if (v.isNotEmpty) {
                  userNameNotifier.value = v;
                }
                Navigator.pop(ctx);
              },
              child: Text(
                'Сохранить',
                style: TextStyle(color: accent, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = plans.length;
    final done = plans.where((p) => p.isDone).length;
    final fav = plans.where((p) => p.isFavorite).length;
    final active = total - done;
    return ValueListenableBuilder<bool>(
      valueListenable: darkThemeNotifier,
      builder: (context, isDark, _) {
        return SingleChildScrollView(
          padding: EdgeInsets.all(30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20),
              Center(
                child: GestureDetector(
                  onTap: () => _editName(context),
                  child: CircleAvatar(
                    radius: 45,
                    backgroundColor: accent,
                    child: Icon(Icons.person, color: bgTop, size: 50),
                  ),
                ),
              ),
              SizedBox(height: 15),
              ValueListenableBuilder<String>(
                valueListenable: userNameNotifier,
                builder: (context, name, _) {
                  return Center(
                    child: GestureDetector(
                      onTap: () => _editName(context),
                      child: Text(
                        name,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: 30),
              Row(
                children: [
                  _statCard('Всего', total.toString()),
                  SizedBox(width: 12),
                  _statCard('Активных', active.toString()),
                  SizedBox(width: 12),
                  _statCard('Готово', done.toString()),
                ],
              ),
              SizedBox(height: 15),
              Row(
                children: [
                  _statCard('Избранных', fav.toString()),
                  SizedBox(width: 12),
                  _statCard(
                    'Прогресс',
                    total == 0 ? '0%' : '${((done / total) * 100).round()}%',
                  ),
                ],
              ),
              SizedBox(height: 30),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isDark ? Icons.dark_mode : Icons.light_mode,
                      color: accent,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isDark ? 'Тёмная тема' : 'Светлая тема',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Switch(
                      value: isDark,
                      activeColor: accent,
                      onChanged: (v) {
                        darkThemeNotifier.value = v;
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.black,
                    padding: EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  icon: Icon(Icons.done_all),
                  label: Text(
                    'Отметить всё готовым',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  onPressed: () {
                    if (plans.isEmpty) return;
                    final updated = plans
                        .map((p) => p.copyWith(isDone: true))
                        .toList();
                    plansNotifier.value = updated;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Все планы выполнены')),
                    );
                  },
                ),
              ),
              SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: accent),
                    padding: EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  icon: Icon(Icons.restart_alt, color: accent),
                  label: Text(
                    'Сбросить статусы',
                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: () {
                    final updated = plans
                        .map((p) => p.copyWith(isDone: false))
                        .toList();
                    plansNotifier.value = updated;
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text('Статусы сброшены')));
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _statCard(String label, String value) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 18, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: accent,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DetailsPage extends StatelessWidget {
  final PlanModel selectedModel;

  const DetailsPage({super.key, required this.selectedModel});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<PlanModel>>(
      valueListenable: plansNotifier,
      builder: (context, all, _) {
        final index = all.indexWhere((p) => p.title == selectedModel.title);
        final model = index == -1 ? selectedModel : all[index];
        return Scaffold(
          backgroundColor: bgTop,
          appBar: AppBar(
            elevation: 0,
            backgroundColor: bgTop,
            iconTheme: IconThemeData(color: accent),
            leading: BackButton(color: accent),
            title: Center(child: Icon(Icons.event_note, color: accent)),
            actions: [
              IconButton(
                icon: Icon(Icons.copy, color: accent),
                onPressed: () {
                  Clipboard.setData(
                    ClipboardData(
                      text: '${model.title} — ${model.description}',
                    ),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Скопировано в буфер')),
                  );
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      model.isDone
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: model.isDone ? accent : Colors.white,
                      size: 30,
                    ),
                    SizedBox(width: 10),
                    Text(
                      model.isDone ? 'Выполнено' : 'В планах',
                      style: TextStyle(color: accent, fontSize: 16),
                    ),
                    Spacer(),
                    IconButton(
                      icon: Icon(
                        model.isFavorite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: accent,
                      ),
                      onPressed: () {
                        if (index == -1) return;
                        final updated = List<PlanModel>.from(
                          plansNotifier.value,
                        );
                        updated[index] = model.copyWith(
                          isFavorite: !model.isFavorite,
                        );
                        plansNotifier.value = updated;
                      },
                    ),
                  ],
                ),
                SizedBox(height: 20),
                Text(
                  model.title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  '${model.category} · ${model.date}',
                  style: TextStyle(color: accent, fontSize: 16),
                ),
                SizedBox(height: 30),
                Text(
                  model.description,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Material(
                      color: accent,
                      child: InkWell(
                        onTap: () {
                          if (index == -1) return;
                          final updated = List<PlanModel>.from(
                            plansNotifier.value,
                          );
                          updated[index] = model.copyWith(
                            isDone: !model.isDone,
                          );
                          plansNotifier.value = updated;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Статус изменён')),
                          );
                        },
                        splashColor: Colors.black.withValues(alpha: 0.15),
                        highlightColor: Colors.black.withValues(alpha: 0.2),
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 15),
                          child: Text(
                            model.isDone
                                ? 'Вернуть в план'
                                : 'Отметить выполненным',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.redAccent),
                      padding: EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    icon: Icon(Icons.delete_outline, color: Colors.redAccent),
                    label: Text(
                      'Удалить план',
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onPressed: () {
                      if (index == -1) return;
                      final updated = List<PlanModel>.from(plansNotifier.value)
                        ..removeAt(index);
                      plansNotifier.value = updated;
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text('План удалён')));
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class PlanModel {
  final String title;
  final String date;
  final String category;
  final String description;
  final bool isDone;
  final bool isFavorite;

  const PlanModel({
    required this.title,
    required this.date,
    required this.category,
    required this.description,
    this.isDone = false,
    this.isFavorite = false,
  });

  PlanModel copyWith({bool? isDone, bool? isFavorite}) {
    return PlanModel(
      title: title,
      date: date,
      category: category,
      description: description,
      isDone: isDone ?? this.isDone,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}

class BottomBarModel {
  final IconData icon;
  final String label;

  const BottomBarModel({required this.icon, required this.label});
}
