
import 'package:flutter/material.dart';

void main() {
  runApp(const NoorEKitabApp());
}

const Color emerald = Color(0xFF075B46);
const Color gold = Color(0xFFD6AD55);
const Color cream = Color(0xFFF8F5EC);

class NoorEKitabApp extends StatelessWidget {
  const NoorEKitabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NOOR E KITAB',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: emerald,
          primary: emerald,
          secondary: gold,
        ),
      ),
      home: const LibraryHome(),
    );
  }
}

class LibraryHome extends StatefulWidget {
  const LibraryHome({super.key});

  @override
  State<LibraryHome> createState() => _LibraryHomeState();
}

class _LibraryHomeState extends State<LibraryHome> {
  int selectedTab = 0;
  String search = '';
  String category = 'All Books';

  final List<Map<String, String>> books = [
    {
      'title': 'The Holy Quran',
      'author': 'Sacred Scripture',
      'category': 'Quran',
      'icon': '📖',
    },
    {
      'title': 'Riyad as-Salihin',
      'author': 'Imam An-Nawawi',
      'category': 'Hadith',
      'icon': '📚',
    },
    {
      'title': 'The Sealed Nectar',
      'author': 'Safiur Rahman',
      'category': 'Seerah',
      'icon': '📕',
    },
    {
      'title': 'Fortress of the Muslim',
      'author': 'Sa'id Al-Qahtani',
      'category': 'Dua',
      'icon': '📗',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final filteredBooks = books.where((book) {
      final matchesSearch =
          book['title']!.toLowerCase().contains(search.toLowerCase()) ||
          book['author']!.toLowerCase().contains(search.toLowerCase());

      final matchesCategory =
          category == 'All Books' || book['category'] == category;

      return matchesSearch && matchesCategory;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: emerald,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.auto_stories, color: gold, size: 30),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'NOOR E KITAB',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    letterSpacing: 1,
                  ),
                ),
                Text(
                  'ISLAMIC DIGITAL LIBRARY',
                  style: TextStyle(fontSize: 9, color: gold),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),

      body: selectedTab == 0
          ? _homeContent(filteredBooks)
          : _otherPage(),

      floatingActionButton: FloatingActionButton(
        backgroundColor: gold,
        foregroundColor: emerald,
        onPressed: _showSubmissionInfo,
        child: const Icon(Icons.add, size: 30),
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE5F0E9),
        onDestinationSelected: (index) {
          setState(() => selectedTab = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            label: 'Library',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            label: 'Favorites',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget _homeContent(List<Map<String, String>> filteredBooks) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [emerald, Color(0xFF063C30)],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                style: TextStyle(color: gold, fontSize: 21),
              ),
              SizedBox(height: 16),
              Text(
                'Discover the Light of Knowledge',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Explore Islamic Books, Knowledge and Wisdom.',
                style: TextStyle(color: Colors.white70),
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.auto_awesome, color: gold),
                  SizedBox(width: 8),
                  Text(
                    'Knowledge is a beautiful light',
                    style: TextStyle(color: gold),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        TextField(
          onChanged: (value) => setState(() => search = value),
          decoration: InputDecoration(
            hintText: 'Search Islamic books...',
            prefixIcon: const Icon(Icons.search, color: emerald),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
          ),
        ),

        const SizedBox(height: 22),

        const Text(
          'Book Categories',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 12),

        SizedBox(
          height: 43,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              'All Books',
              'Quran',
              'Hadith',
              'Seerah',
              'Dua',
            ].map((item) {
              final selected = category == item;
              return Padding(
                padding: const EdgeInsets.only(right: 9),
                child: ChoiceChip(
                  label: Text(item),
                  selected: selected,
                  selectedColor: emerald,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : emerald,
                  ),
                  onSelected: (_) {
                    setState(() => category = item);
                  },
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 22),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Explore Books',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            Text(
              '${filteredBooks.length} Books',
              style: const TextStyle(color: emerald),
            ),
          ],
        ),

        const SizedBox(height: 12),

        if (filteredBooks.isEmpty)
          const Padding(
            padding: EdgeInsets.all(25),
            child: Center(child: Text('No books found.')),
          ),

        ...filteredBooks.map((book) => _bookCard(book)),
      ],
    );
  }

  Widget _bookCard(Map<String, String> book) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          width: 55,
          height: 65,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF1E9),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              book['icon']!,
              style: const TextStyle(fontSize: 28),
            ),
          ),
        ),
        title: Text(
          book['title']!,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${book['author']}\n${book['category']}',
        ),
        isThreeLine: true,
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 17,
          color: emerald,
        ),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Book reader will be added in the next stage.'),
            ),
          );
        },
      ),
    );
  }

  Widget _otherPage() {
    final titles = [
      'Home',
      'My Library',
      'My Favorites',
      'Settings',
    ];

    final icons = [
      Icons.home,
      Icons.menu_book,
      Icons.favorite,
      Icons.settings,
    ];

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icons[selectedTab], size: 65, color: emerald),
          const SizedBox(height: 15),
          Text(
            titles[selectedTab],
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: emerald,
            ),
          ),
          const SizedBox(height: 8),
          const Text('More features are coming soon.'),
        ],
      ),
    );
  }

  void _showSubmissionInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Submit Your Book'),
        content: const Text(
          'Community book submission and admin approval '
          'will be connected with Firebase in a later stage.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
