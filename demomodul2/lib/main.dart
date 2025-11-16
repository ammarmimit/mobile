import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('favorites');

  final prefs = await SharedPreferences.getInstance();
  final isDarkMode = prefs.getBool('isDarkMode') ?? false;
  final spacing = prefs.getDouble('spacing') ?? 16.0;
  final scaleFactor = prefs.getDouble('scaleFactor') ?? 1.0;

  runApp(MyApp(
    isDarkMode: isDarkMode,
    initialSpacing: spacing,
    initialScaleFactor: scaleFactor,
  ));
}

class MyApp extends StatefulWidget {
  final bool isDarkMode;
  final double initialSpacing;
  final double initialScaleFactor;

  const MyApp({
    super.key,
    required this.isDarkMode,
    required this.initialSpacing,
    required this.initialScaleFactor,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late bool isDarkMode;

  @override
  void initState() {
    isDarkMode = widget.isDarkMode;
    super.initState();
  }

  void toggleTheme(bool value) async {
    setState(() {
      isDarkMode = value;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', isDarkMode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Katalog Produk Dinamis',
      debugShowCheckedModeBanner: false,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: Colors.blueAccent,
        scaffoldBackgroundColor: Colors.grey[100],
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blueAccent,
          foregroundColor: Colors.white,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.black87),
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.blue[900],
        scaffoldBackgroundColor: const Color(0xFF121212),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.blue[900],
          foregroundColor: Colors.white,
          titleTextStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.white),
        ),
      ),
      home: ProductCatalogPage(
        isDarkMode: isDarkMode,
        onThemeChanged: toggleTheme,
        initialSpacing: widget.initialSpacing,
        initialScaleFactor: widget.initialScaleFactor,
      ),
    );
  }
}

class ProductCatalogPage extends StatefulWidget {
  final bool isDarkMode;
  final Function(bool) onThemeChanged;
  final double initialSpacing;
  final double initialScaleFactor;

  const ProductCatalogPage({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
    required this.initialSpacing,
    required this.initialScaleFactor,
  });

  @override
  State<ProductCatalogPage> createState() => _ProductCatalogPageState();
}

class _ProductCatalogPageState extends State<ProductCatalogPage> {
  late double _spacing;
  late double _scaleFactor;
  int? _selectedIndex;
  late Box favoritesBox;

  final List<ProductItem> _products = List.generate(
    12,
    (index) => ProductItem(
      name: 'Produk ${index + 1}',
      color: Colors.primaries[index % Colors.primaries.length],
    ),
  );

  @override
  void initState() {
    super.initState();
    favoritesBox = Hive.box('favorites');
    _spacing = widget.initialSpacing;
    _scaleFactor = widget.initialScaleFactor;
  }

  Future<void> _saveSpacing(double value) async {
    setState(() {
      _spacing = value;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('spacing', value);
  }

  Future<void> _saveScaleFactor(double value) async {
    setState(() {
      _scaleFactor = value;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('scaleFactor', value);
  }

  bool isFavorite(String productName) {
    return favoritesBox.containsKey(productName);
  }

  void toggleFavorite(String productName) {
    if (isFavorite(productName)) {
      favoritesBox.delete(productName);
    } else {
      favoritesBox.put(productName, true);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDark = widget.isDarkMode;

    int crossAxisCount;
    if (width < 600) {
      crossAxisCount = 2;
    } else if (width < 900) {
      crossAxisCount = 3;
    } else {
      crossAxisCount = 4;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog Produk Dinamis'),
        actions: [
          Tooltip(
            message: isDark ? 'Mode Terang' : 'Mode Gelap',
            child: Switch(
              value: isDark,
              onChanged: widget.onThemeChanged,
              thumbColor: WidgetStateProperty.all(
                isDark ? Colors.blueAccent : Colors.white,
              ),
              trackColor: WidgetStateProperty.all(
                isDark ? Colors.white30 : Colors.blue[100],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Text(
                      'Jarak Item:',
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    Expanded(
                      child: Slider(
                        min: 8,
                        max: 32,
                        value: _spacing,
                        onChanged: _saveSpacing,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Text(
                      'Skala Item:',
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    Expanded(
                      child: Slider(
                        min: 0.8,
                        max: 1.2,
                        value: _scaleFactor,
                        onChanged: _saveScaleFactor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.all(_spacing),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: _spacing,
                mainAxisSpacing: _spacing,
                childAspectRatio: 0.85,
              ),
              itemCount: _products.length,
              itemBuilder: (context, index) {
                final product = _products[index];
                final isSelected = _selectedIndex == index;
                final favorite = isFavorite(product.name);

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedIndex = isSelected ? null : index;
                    });
                  },
                  child: AnimatedScale(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutBack,
                    scale: isSelected ? _scaleFactor * 1.15 : _scaleFactor,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOut,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? product.color.withAlpha(218) // ganti withOpacity ke withAlpha
                            : product.color.withAlpha(140),
                        borderRadius:
                            BorderRadius.circular(isSelected ? 20 : 12),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: product.color.withAlpha(153),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ]
                            : [],
                        border: isSelected
                            ? Border.all(
                                color: isDark ? Colors.white : Colors.black,
                                width: 2,
                              )
                            : null,
                      ),
                      child: Stack(
                        children: [
                          Center(
                            child: AnimatedOpacity(
                              duration: const Duration(milliseconds: 300),
                              opacity: isSelected ? 1.0 : 0.8,
                              child: Text(
                                product.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                          Positioned(
                            right: 8,
                            top: 8,
                            child: IconButton(
                              icon: Icon(
                                favorite ? Icons.star : Icons.star_border,
                                color: favorite ? Colors.yellow : Colors.grey,
                              ),
                              onPressed: () {
                                toggleFavorite(product.name);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ProductItem {
  final String name;
  final Color color;
  ProductItem({required this.name, required this.color});
}

