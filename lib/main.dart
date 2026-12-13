
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Color emerald = Color(0xFF075B46);
const Color gold = Color(0xFFD6AD55);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NoorEKitabApp());
}

class NoorEKitabApp extends StatefulWidget {
  const NoorEKitabApp({super.key});

  @override
  State<NoorEKitabApp> createState() => _NoorEKitabAppState();
}

class _NoorEKitabAppState extends State<NoorEKitabApp> {
  bool darkMode = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NOOR E KITAB',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: emerald,
          brightness: darkMode ? Brightness.dark : Brightness.light,
        ),
        scaffoldBackgroundColor:
            darkMode ? const Color(0xFF151C19) : const Color(0xFFF8F5EC),
      ),
      home: LibraryHome(
        darkMode: darkMode,
        onThemeChanged: (value) {
          setState(() => darkMode = value);
        },
      ),
    );
  }
}

class LibraryHome extends StatefulWidget {
  final bool darkMode;
  final ValueChanged<bool> onThemeChanged;

  const LibraryHome({
    super.key,
    required this.darkMode,
    required this.onThemeChanged,
  });

  @override
  State<LibraryHome> createState() => _LibraryHomeState();
}

class _LibraryHomeState extends State<LibraryHome> {
  int selectedTab = 0;
  String search = '';
  String userName = 'My Profile';
  String? photoPath;
  String language = 'বাংলা';

  List<Map<String, dynamic>> books = [];
  List<String> favorites = [];
  List<String> likedBooks = [];
  List<String> history = [];

  final picker = ImagePicker();

  final List<Map<String, dynamic>> sampleBooks = [
    {
      'title': 'The Holy Quran',
      'author': 'Sacred Scripture',
      'category': 'Quran',
      'path': '',
    },
    {
      'title': 'Riyad as-Salihin',
      'author': 'Imam An-Nawawi',
      'category': 'Hadith',
      'path': '',
    },
    {
      'title': 'The Sealed Nectar',
      'author': 'Safiur Rahman',
      'category': 'Seerah',
      'path': '',
    },
    {
      'title': 'Fortress of the Muslim',
      'author': "Sa'id Al-Qahtani",
      'category': 'Dua',
      'path': '',
    },
  ];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    final savedBooks = prefs.getString('uploaded_books');
    setState(() {
      userName = prefs.getString('user_name') ?? 'My Profile';
      photoPath = prefs.getString('photo_path');
      language = prefs.getString('language') ?? 'বাংলা';
      favorites = prefs.getStringList('favorites') ?? [];
      likedBooks = prefs.getStringList('liked') ?? [];
      history = prefs.getStringList('history') ?? [];

      if (savedBooks != null) {
        books = List<Map<String, dynamic>>.from(
          jsonDecode(savedBooks),
        );
      }
    });
  }

  Future<void> saveBooks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('uploaded_books', jsonEncode(books));
  }

  Future<void> saveProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', userName);
    if (photoPath != null) {
      await prefs.setString('photo_path', photoPath!);
    }
  }

  Future<void> toggleFavorite(String title) async {
    setState(() {
      if (favorites.contains(title)) {
        favorites.remove(title);
      } else {
        favorites.add(title);
      }
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorites', favorites);
  }

  Future<void> toggleLike(String title) async {
    setState(() {
      if (likedBooks.contains(title)) {
        likedBooks.remove(title);
      } else {
        likedBooks.add(title);
      }
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('liked', likedBooks);
  }

  List<Map<String, dynamic>> get allBooks => [
        ...sampleBooks,
        ...books,
      ];

  List<Map<String, dynamic>> get filteredBooks {
    return allBooks.where((book) {
      final title = book['title'].toString().toLowerCase();
      final author = book['author'].toString().toLowerCase();
      return title.contains(search.toLowerCase()) ||
          author.contains(search.toLowerCase());
    }).toList();
  }

  Future<void> pickProfilePhoto() async {
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    setState(() => photoPath = image.path);
    await saveProfile();
  }

  Future<void> editName() async {
    final controller = TextEditingController(text: userName);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Your Name'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Enter your name',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isNotEmpty) {
                setState(() => userName = controller.text.trim());
                await saveProfile();
              }
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> uploadPdf() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result == null || result.files.single.path == null) return;

    final file = result.files.single;
    final titleController = TextEditingController(
      text: file.name.replaceAll('.pdf', ''),
    );
    final authorController = TextEditingController();

    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Book Information'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Book Title'),
            ),
            TextField(
              controller: authorController,
              decoration: const InputDecoration(labelText: 'Author'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final title = titleController.text.trim();
              if (title.isEmpty) return;

              setState(() {
                books.add({
                  'title': title,
                  'author': authorController.text.trim().isEmpty
                      ? 'Unknown Author'
                      : authorController.text.trim(),
                  'category': 'Uploaded',
                  'path': file.path!,
                });
              });

              await saveBooks();

              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Upload'),
          ),
        ],
      ),
    );
  }

  Future<void> scanBook() async {
    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ScannerPage(
          onPdfCreated: (path, title) async {
            setState(() {
              books.add({
                'title': title,
                'author': userName,
                'category': 'Scanned',
                'path': path,
              });
            });
            await saveBooks();
          },
        ),
      ),
    );
  }

  void openBook(Map<String, dynamic> book) {
    final path = book['path']?.toString() ?? '';

    if (path.isEmpty || !File(path).existsSync()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'এই বইটির PDF এখনো যোগ করা হয়নি। নিজের PDF আপলোড করো।',
          ),
        ),
      );
      return;
    }

    setState(() {
      history.remove(book['title'].toString());
      history.insert(0, book['title'].toString());
    });

    SharedPreferences.getInstance().then(
      (prefs) => prefs.setStringList('history', history),
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PdfReaderPage(
          path: path,
          title: book['title'].toString(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      homePage(),
      libraryPage(),
      favoritesPage(),
      profilePage(),
      settingsPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: emerald,
        foregroundColor: Colors.white,
        title: const Row(
          children: [
            Icon(Icons.auto_stories, color: gold, size: 29),
            SizedBox(width: 9),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'NOOR E KITAB',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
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
      ),
      body: pages[selectedTab],
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: gold,
        foregroundColor: emerald,
        onPressed: () {
          showModalBottomSheet(
            context: context,
            builder: (context) => SafeArea(
              child: Wrap(
                children: [
                  ListTile(
                    leading: const Icon(Icons.document_scanner),
                    title: const Text('Scan Book with Camera'),
                    onTap: () {
                      Navigator.pop(context);
                      scanBook();
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.picture_as_pdf),
                    title: const Text('Upload PDF Book'),
                    onTap: () {
                      Navigator.pop(context);
                      uploadPdf();
                    },
                  ),
                ],
              ),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Book'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: (index) {
          setState(() => selectedTab = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book),
            label: 'Library',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            label: 'Favorites',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget homePage() {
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
              SizedBox(height: 15),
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
            ],
          ),
        ),
        const SizedBox(height: 20),
        searchBox(),
        const SizedBox(height: 20),
        const Text(
          'Explore Books',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...filteredBooks.map(bookCard),
      ],
    );
  }

  Widget libraryPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'My Library',
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 15),
        searchBox(),
        const SizedBox(height: 15),
        ...filteredBooks.map(bookCard),
      ],
    );
  }

  Widget searchBox() {
    return TextField(
      onChanged: (value) => setState(() => search = value),
      decoration: InputDecoration(
        hintText: 'Search books or authors...',
        prefixIcon: const Icon(Icons.search, color: emerald),
        filled: true,
        fillColor: Theme.of(context).cardColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget bookCard(Map<String, dynamic> book) {
    final title = book['title'].toString();
    final isFavorite = favorites.contains(title);
    final isLiked = likedBooks.contains(title);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFE5F0E9),
          child: Icon(Icons.menu_book, color: emerald),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${book['author']} • ${book['category']}',
        ),
        onTap: () => openBook(book),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'favorite') toggleFavorite(title);
            if (value == 'like') toggleLike(title);
            if (value == 'read') openBook(book);
          },
          itemBuilder: (_) => [
            PopupMenuItem(
              value: 'read',
              child: const Text('Read Book'),
            ),
            PopupMenuItem(
              value: 'favorite',
              child: Text(
                isFavorite ? 'Remove Favorite' : 'Add to Favorites',
              ),
            ),
            PopupMenuItem(
              value: 'like',
              child: Text(isLiked ? 'Unlike Book' : 'Like Book'),
            ),
          ],
          icon: const Icon(Icons.more_vert),
        ),
      ),
    );
  }

  Widget favoritesPage() {
    final favoriteBooks = allBooks.where(
      (book) => favorites.contains(book['title'].toString()),
    ).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'My Favorite Books',
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 15),
        if (favoriteBooks.isEmpty)
          const Center(child: Text('No favorite books yet.')),
        ...favoriteBooks.map(bookCard),
      ],
    );
  }

  Widget profilePage() {
    final myBooks = books.where(
      (book) => book['author'] == userName,
    ).toList();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 15),
        Center(
          child: GestureDetector(
            onTap: pickProfilePhoto,
            child: CircleAvatar(
              radius: 55,
              backgroundColor: emerald,
              backgroundImage: photoPath != null &&
                      File(photoPath!).existsSync()
                  ? FileImage(File(photoPath!))
                  : null,
              child: photoPath == null
                  ? const Icon(Icons.add_a_photo, color: Colors.white, size: 35)
                  : null,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            userName,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Center(
          child: TextButton.icon(
            onPressed: editName,
            icon: const Icon(Icons.edit),
            label: const Text('Edit Profile'),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: statCard('Uploaded Books', books.length),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: statCard('My Likes', likedBooks.length),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: statCard('Favorites', favorites.length),
            ),
          ],
        ),
        const SizedBox(height: 25),
        const Text(
          'My Uploaded Books',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        if (myBooks.isEmpty)
          const Text('You have not uploaded any books yet.'),
        ...myBooks.map(bookCard),
      ],
    );
  }

  Widget statCard(String label, int count) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              '$count',
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: emerald,
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget settingsPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Settings',
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 15),
        SwitchListTile(
          secondary: const Icon(Icons.dark_mode),
          title: const Text('Dark Theme'),
          value: widget.darkMode,
          onChanged: widget.onThemeChanged,
        ),
        ListTile(
          leading: const Icon(Icons.language),
          title: const Text('App Language'),
          subtitle: Text(language),
          trailing: DropdownButton<String>(
            value: language,
            items: const [
              DropdownMenuItem(value: 'বাংলা', child: Text('বাংলা')),
              DropdownMenuItem(value: 'English', child: Text('English')),
              DropdownMenuItem(value: 'العربية', child: Text('العربية')),
            ],
            onChanged: (value) async {
              if (value == null) return;
              setState(() => language = value);
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString('language', value);
            },
          ),
        ),
        ListTile(
          leading: const Icon(Icons.person),
          title: const Text('Edit Profile'),
          onTap: editName,
        ),
        ListTile(
          leading: const Icon(Icons.photo),
          title: const Text('Change Profile Photo'),
          onTap: pickProfilePhoto,
        ),
        ListTile(
          leading: const Icon(Icons.upload_file),
          title: const Text('Upload PDF Book'),
          onTap: uploadPdf,
        ),
        ListTile(
          leading: const Icon(Icons.document_scanner),
          title: const Text('Scan Pages with Camera'),
          onTap: scanBook,
        ),
        ListTile(
          leading: const Icon(Icons.history),
          title: const Text('Reading History'),
          onTap: () {
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Reading History'),
                content: SizedBox(
                  width: double.maxFinite,
                  child: history.isEmpty
                      ? const Text('No reading history yet.')
                      : ListView(
                          shrinkWrap: true,
                          children: history.map(Text.new).toList(),
                        ),
                ),
              ),
            );
          },
        ),
        const ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('About NOOR E KITAB'),
          subtitle: Text('Islamic Digital Library'),
        ),
      ],
    );
  }
}

class PdfReaderPage extends StatelessWidget {
  final String path;
  final String title;

  const PdfReaderPage({
    super.key,
    required this.path,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: emerald,
        foregroundColor: Colors.white,
      ),
      body: PDFView(
        filePath: path,
        enableSwipe: true,
        swipeHorizontal: false,
        autoSpacing: true,
        pageFling: true,
      ),
    );
  }
}

class ScannerPage extends StatefulWidget {
  final Future<void> Function(String path, String title) onPdfCreated;

  const ScannerPage({
    super.key,
    required this.onPdfCreated,
  });

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  final picker = ImagePicker();
  final List<XFile> pages = [];
  bool creating = false;

  Future<void> capturePage() async {
    final photo = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 90,
    );

    if (photo != null) {
      setState(() => pages.add(photo));
    }
  }

  Future<void> createPdf() async {
    if (pages.isEmpty) return;

    setState(() => creating = true);

    try {
      final document = pw.Document();

      for (final page in pages) {
        final Uint8List bytes = await page.readAsBytes();

        document.addPage(
          pw.Page(
            build: (_) => pw.Center(
              child: pw.Image(
                pw.MemoryImage(bytes),
                fit: pw.BoxFit.contain,
              ),
            ),
          ),
        );
      }

      final directory = await getApplicationDocumentsDirectory();
      final fileName =
          'Noor_Book_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final file = File('${directory.path}/$fileName');

      await file.writeAsBytes(await document.save());

      await widget.onPdfCreated(file.path, 'Scanned Book');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PDF created successfully!')),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('PDF creation failed: $e')),
      );
    } finally {
      if (mounted) setState(() => creating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Scanner'),
        backgroundColor: emerald,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Scanned Pages: ${pages.length}',
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: pages.isEmpty
                ? const Center(
                    child: Text('Tap the camera button to scan pages.'),
                  )
                : ReorderableListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: pages.length,
                    onReorder: (oldIndex, newIndex) {
                      setState(() {
                        if (newIndex > oldIndex) newIndex--;
                        final item = pages.removeAt(oldIndex);
                        pages.insert(newIndex, item);
                      });
                    },
                    itemBuilder: (context, index) {
                      return Card(
                        key: ValueKey(pages[index].path),
                        child: ListTile(
                          leading: Image.file(
                            File(pages[index].path),
                            width: 50,
                            height: 60,
                            fit: BoxFit.cover,
                          ),
                          title: Text('Page ${index + 1}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              setState(() => pages.removeAt(index));
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: capturePage,
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Scan Page'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: creating ? null : createPdf,
                    icon: const Icon(Icons.picture_as_pdf),
                    label: Text(creating ? 'Creating...' : 'Create PDF'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
