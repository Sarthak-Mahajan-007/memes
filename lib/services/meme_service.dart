import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:memes/models/meme_models.dart';

class MemeService {
  static Future<List<Meme>?> fetchMemes({String? subreddit, int count = 20}) async {
    List<Meme> allMemes = [];
    
    if (subreddit != null && subreddit.isNotEmpty) {
      // For specific subreddit, make multiple requests to get more memes
      // The API only returns one meme per request for specific subreddits
      for (int i = 0; i < count; i++) {
        try {
          final url = Uri.parse('https://meme-api.com/gimme/$subreddit');
          final response = await http.get(url);
          
          if (response.statusCode == 200) {
            final data = json.decode(response.body);
            final meme = Meme.fromJson(data as Map<String, dynamic>);
            
            // Avoid duplicates by checking if we already have this meme
            bool isDuplicate = allMemes.any((existingMeme) => 
                existingMeme.url == meme.url || existingMeme.title == meme.title);
            
            if (!isDuplicate) {
              allMemes.add(meme);
            }
            
            // If we have enough unique memes, break
            if (allMemes.length >= count) {
              break;
            }
          }
        } catch (e) {
          // Continue with next request if one fails
          continue;
        }
      }
      
      return allMemes.isNotEmpty ? allMemes : null;
    } else {
      // For random memes: https://meme-api.com/gimme/count
      final url = Uri.parse('https://meme-api.com/gimme/$count');
      
      try {
        final response = await http.get(url);
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          
          // Handle both single meme and multiple memes response
          List<dynamic> memesList;
          if (data['memes'] != null) {
            // Multiple memes response
            memesList = data['memes'] as List<dynamic>;
          } else {
            // Single meme response - wrap in list
            memesList = [data];
          }
          
          final memes = memesList
              .map((meme) => Meme.fromJson(meme as Map<String, dynamic>))
              .toList();
          return memes;
        } else {
          throw Exception('Failed to load memes');
        }
      } catch (e) {
        // Error fetching memes
        return null;
      }
    }
  }
} 