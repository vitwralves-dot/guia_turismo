import 'package:flutter/material.dart';

void main() => runApp(const TourismApp());

class TourismApp extends StatefulWidget {
  const TourismApp({super.key});

  @override
  State<TourismApp> createState() => _TourismAppState();
}

class _TourismAppState extends State<TourismApp> {
  ThemeMode themeMode = ThemeMode.light;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Guia de Turismo',
      themeMode: themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF145A74)),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF145A74),
          brightness: Brightness.dark,
        ),
      ),
      home: LoginPage(
        isDark: themeMode == ThemeMode.dark,
        onThemeChanged: () => setState(() {
          themeMode = themeMode == ThemeMode.light
              ? ThemeMode.dark
              : ThemeMode.light;
        }),
      ),
    );
  }
}

class Place {
  const Place({
    required this.name,
    required this.category,
    required this.location,
    required this.rating,
    required this.color,
  });

  final String name;
  final String category;
  final String location;
  final double rating;
  final Color color;
}

const places = [
  Place(
    name: 'Praia dos Carneiros',
    category: 'Praias',
    location: 'Tamandaré, Pernambuco',
    rating: 4.9,
    color: Color(0xFF7EB6C7),
  ),
  Place(
    name: 'Instituto Ricardo Brennand',
    category: 'Museus',
    location: 'Várzea, Recife',
    rating: 4.7,
    color: Color(0xFFD3A47C),
  ),
  Place(
    name: 'Serra do Catimbau',
    category: 'Natureza',
    location: 'Buíque, Pernambuco',
    rating: 4.8,
    color: Color(0xFF72A269),
  ),
  Place(
    name: 'Marco Zero',
    category: 'Restaurantes',
    location: 'Recife Antigo',
    rating: 4.6,
    color: Color(0xFFDC9B78),
  ),
];

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.isDark,
    required this.onThemeChanged,
  });

  final bool isDark;
  final VoidCallback onThemeChanged;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;
  String selectedCategory = 'Todos';
  String search = '';
  final favorites = <String>{};

  @override
  Widget build(BuildContext context) {
    final filtered = places.where((place) {
      final categoryMatches =
          selectedCategory == 'Todos' || place.category == selectedCategory;
      final textMatches =
          place.name.toLowerCase().contains(search.toLowerCase()) ||
          place.location.toLowerCase().contains(search.toLowerCase());
      final favoriteMatches =
          selectedIndex != 2 || favorites.contains(place.name);
      return categoryMatches && textMatches && favoriteMatches;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Guia de Pernambuco',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: widget.isDark ? 'Tema claro' : 'Tema escuro',
            onPressed: widget.onThemeChanged,
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
          ),
          IconButton(
            tooltip: 'Entrar',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => LoginPage(
                  isDark: widget.isDark,
                  onThemeChanged: widget.onThemeChanged,
                ),
              ),
            ),
            icon: const CircleAvatar(
              radius: 15,
              child: Icon(Icons.person, size: 18),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: selectedIndex == 1
          ? const MapPage()
          : SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1000),
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(
                        selectedIndex == 2
                            ? 'Meus favoritos'
                            : 'Descubra lugares incríveis',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      SearchBar(
                        hintText: 'Buscar destinos ou cidades',
                        leading: const Icon(Icons.search),
                        onChanged: (value) => setState(() => search = value),
                      ),
                      const SizedBox(height: 16),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children:
                              [
                                'Todos',
                                'Praias',
                                'Museus',
                                'Natureza',
                                'Restaurantes',
                              ].map((category) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: FilterChip(
                                    label: Text(category),
                                    selected: selectedCategory == category,
                                    onSelected: (_) => setState(
                                      () => selectedCategory = category,
                                    ),
                                  ),
                                );
                              }).toList(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (filtered.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 56),
                          child: Column(
                            children: [
                              Icon(Icons.favorite_border, size: 52),
                              SizedBox(height: 12),
                              Text('Nenhum lugar encontrado'),
                            ],
                          ),
                        )
                      else
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final columns = constraints.maxWidth >= 760 ? 2 : 1;
                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: filtered.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: columns,
                                    mainAxisExtent: 152,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 12,
                                  ),
                              itemBuilder: (context, index) {
                                final place = filtered[index];
                                final favorite = favorites.contains(place.name);
                                return Card(
                                  clipBehavior: Clip.antiAlias,
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 112,
                                        height: double.infinity,
                                        color: place.color,
                                        child: const Icon(
                                          Icons.landscape,
                                          size: 54,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.all(12),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      place.name,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 16,
                                                      ),
                                                    ),
                                                  ),
                                                  IconButton(
                                                    visualDensity:
                                                        VisualDensity.compact,
                                                    onPressed: () =>
                                                        setState(() {
                                                          if (favorite) {
                                                            favorites.remove(
                                                              place.name,
                                                            );
                                                          } else {
                                                            favorites.add(
                                                              place.name,
                                                            );
                                                          }
                                                        }),
                                                    icon: Icon(
                                                      favorite
                                                          ? Icons.favorite
                                                          : Icons
                                                                .favorite_border,
                                                      color: favorite
                                                          ? Colors.red
                                                          : null,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Text(
                                                place.location,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall,
                                              ),
                                              const Spacer(),
                                              Row(
                                                children: [
                                                  const Icon(
                                                    Icons.star,
                                                    size: 18,
                                                    color: Colors.amber,
                                                  ),
                                                  Text(' ${place.rating}'),
                                                  const Spacer(),
                                                  IconButton(
                                                    visualDensity:
                                                        VisualDensity.compact,
                                                    tooltip: 'Ver no mapa',
                                                    onPressed: () => setState(
                                                      () => selectedIndex = 1,
                                                    ),
                                                    icon: const Icon(
                                                      Icons.location_on,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) => setState(() => selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explorar',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Mapa',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favoritos',
          ),
        ],
      ),
    );
  }
}

class MapPage extends StatelessWidget {
  const MapPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          height: double.infinity,
          color: const Color(0xFFE8E4D8),
          child: CustomPaint(painter: _MapPainter()),
        ),
        Positioned(left: 60, top: 140, child: _mapPin()),
        Positioned(right: 90, top: 110, child: _mapPin()),
        Positioned(left: 200, top: 280, child: _mapPin()),
        Positioned(left: 110, bottom: 180, child: _mapPin()),
        Positioned(
          left: 16,
          right: 16,
          bottom: 16,
          child: Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.my_location)),
              title: const Text('Sua localização'),
              subtitle: const Text('Pronto para encontrar lugares próximos'),
              trailing: FilledButton(
                onPressed: () {},
                child: const Text('Localizar'),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _mapPin() {
    return const Icon(Icons.location_on, color: Color(0xFFE94F37), size: 38);
  }
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final border = Paint()
      ..color = const Color(0xFFCBC6B7)
      ..strokeWidth = 11
      ..style = PaintingStyle.stroke;
    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke;

    final lines = [
      [Offset(0, size.height * .20), Offset(size.width, size.height * .38)],
      [Offset(size.width * .15, 0), Offset(size.width * .75, size.height)],
      [Offset(0, size.height * .75), Offset(size.width, size.height * .62)],
    ];

    for (final points in lines) {
      canvas.drawLine(points[0], points[1], border);
      canvas.drawLine(points[0], points[1], road);
    }

    final park = Paint()..color = const Color(0xFFAEC7A1);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * .62, size.height * .38, 130, 130),
        const Radius.circular(24),
      ),
      park,
    );

    final water = Paint()..color = const Color(0xFFABD1D8);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-40, size.height * .45, 150, size.height * .35),
        const Radius.circular(60),
      ),
      water,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class LoginPage extends StatelessWidget {
  const LoginPage({
    super.key,
    required this.isDark,
    required this.onThemeChanged,
  });

  final bool isDark;
  final VoidCallback onThemeChanged;

  void enterApp(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            HomePage(isDark: isDark, onThemeChanged: onThemeChanged),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Guia de Pernambuco'),
        actions: [
          IconButton(
            tooltip: isDark ? 'Tema claro' : 'Tema escuro',
            onPressed: onThemeChanged,
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Card(
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.travel_explore, size: 64),
                  const SizedBox(height: 16),
                  Text(
                    'Bem-vindo a Pernambuco',
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Entre para salvar praias, museus e destinos favoritos.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => enterApp(context),
                      icon: const Icon(Icons.g_mobiledata, size: 28),
                      label: const Text('Continuar com Google'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => enterApp(context),
                    child: const Text('Continuar sem login'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
