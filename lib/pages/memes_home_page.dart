import 'package:flutter/material.dart';
import 'package:memes/models/meme_models.dart';
import 'package:memes/widgets/meme_card.dart';
import 'package:memes/services/meme_service.dart';

class MemesHomePage extends StatefulWidget {
  const MemesHomePage({super.key});

  @override
  State<MemesHomePage> createState() => _MemesHomePageState();
}

class _MemesHomePageState extends State<MemesHomePage> {
  List<Meme> memes = [];
  bool isLoading = true;
  Color backgroundColor = Colors.white;
  String? selectedSubreddit;
  final TextEditingController _subredditController = TextEditingController();

  // Popular meme subreddits
  final List<String> popularSubreddits = [
    'memes',
    'dankmemes',
    'funny',
    'me_irl',
    'wholesomememes',
    'PrequelMemes',
    'lotrmemes',
    'HistoryMemes',
    'ProgrammerHumor',
    'Animemes',
    'AdviceAnimals',
    'meirl',
  ];

  @override
  void initState() {
    super.initState();
    fetchMemes();
  }

  @override
  void dispose() {
    _subredditController.dispose();
    super.dispose();
  }

  Future<void> fetchMemes({String? subreddit}) async {
    setState(() {
      isLoading = true;
    });
    
    // Show loading message for subreddit-specific requests
    if (subreddit != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Loading memes from r/$subreddit...'),
            duration: const Duration(seconds: 1),
          ),
        );
      }
    }
    
    final fetchedMemes = await MemeService.fetchMemes(subreddit: subreddit);
    if (fetchedMemes != null) {
      setState(() {
        memes = fetchedMemes;
        isLoading = false;
        selectedSubreddit = subreddit;
      });
      
      // Show success message
      if (mounted && subreddit != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Loaded ${fetchedMemes.length} memes from r/$subreddit'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } else {
      setState(() {
        isLoading = false;
      });
      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              subreddit != null 
                ? 'Error fetching memes from r/$subreddit. Please try again.'
                : 'Error fetching memes. Please try again.'
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void updateBackgroundColor(Color color) {
    setState(() {
      backgroundColor = color;
    });
  }

  void _showSubredditDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Select Subreddit'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Popular subreddits
              const Text('Popular Subreddits:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: popularSubreddits.map((subreddit) {
                  return ActionChip(
                    label: Text('r/$subreddit'),
                    onPressed: () {
                      Navigator.of(context).pop();
                      fetchMemes(subreddit: subreddit);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              const Text('Custom Subreddit:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: _subredditController,
                decoration: const InputDecoration(
                  hintText: 'Enter subreddit name (e.g., memes)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final subreddit = _subredditController.text.trim();
                if (subreddit.isNotEmpty) {
                  Navigator.of(context).pop();
                  fetchMemes(subreddit: subreddit);
                  _subredditController.clear();
                }
              },
              child: const Text('Load'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                fetchMemes(); // Load random memes
              },
              child: const Text('Random'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue.shade900,
        title: Text(
          selectedSubreddit != null ? 'r/$selectedSubreddit' : 'Memes',
          style: const TextStyle(color: Colors.white)
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.list, color: Colors.white),
            onPressed: _showSubredditDialog,
            tooltip: 'Select Subreddit',
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              fetchMemes(subreddit: selectedSubreddit);
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: const Text('Help'),
                content: const Text(
                  '• Tap the subreddit icon to select a specific subreddit\n'
                  '• Use the refresh button to load new memes\n'
                  '• Tap "View Post" to see the original Reddit post\n'
                  '• Popular subreddits are available for quick access',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('OK'),
                  ),
                ],
              );
            },
          );
        },
        backgroundColor: Colors.blue.shade800,
        child: const Icon(Icons.help_outline, color: Colors.white),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade100, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: isLoading
              ? const CircularProgressIndicator()
              : memes.isEmpty
                  ? const Text('No memes available')
                  : ListView.builder(
                      itemCount: memes.length,
                      itemBuilder: (context, index) {
                        final meme = memes[index];
                        return MemeCard(
                          title: meme.title,
                          imageUrl: meme.url,
                          ups: meme.ups,
                          postLink: meme.postLink,
                          subreddit: meme.subreddit,
                          onColorExtracted: updateBackgroundColor,
                        );
                      },
                    ),
        ),
      ),
    );
  }
} 