import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List comments = [];
  List filteredComments = [];
  bool isLoading = true;
  final TextEditingController searchController = TextEditingController();

  Future<void> fetchComments() async {
    final url =
        Uri.parse('https://jsonplaceholder.typicode.com/posts/1/comments');

    try {
      final response = await http.get(
        url,
        headers: {
          "Accept": "application/json",
          "User-Agent": "FlutterApp",
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          comments = jsonDecode(response.body);
          filteredComments = comments;
          isLoading = false;
        });
      } else {
        print("Xatolik: ${response.statusCode}");
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      print("Exception: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  void filterComments(String query) {
    final filtered = comments.where((comment) {
      final name = comment['name'].toString().toLowerCase();
      final email = comment['email'].toString().toLowerCase();
      final search = query.toLowerCase();
      return name.contains(search) || email.contains(search);
    }).toList();

    setState(() {
      filteredComments = filtered;
    });
  }

  @override
  void initState() {
    super.initState();
    fetchComments();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Comments"),
        backgroundColor: Colors.blueAccent,
      ),
      body: Column(
        children: [
          // 🔹 Beautiful search box
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.blueGrey.shade50,
                borderRadius: BorderRadius.circular(30), // silliq cheka
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.3),
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: TextField(
                controller: searchController,
                decoration: InputDecoration(
                  hintText: 'Search by name or email',
                  border: InputBorder.none,
                  prefixIcon: const Icon(Icons.search, color: Colors.blueAccent),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                ),
                onChanged: filterComments,
              ),
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    itemCount: filteredComments.length,
                    itemBuilder: (context, index) {
                      final comment = filteredComments[index];
                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 3,
                        margin: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        child: ListTile(
                          title: Text(comment['name'],
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold)),
                          subtitle: Text(comment['body']),
                          trailing: Text(comment['email'],
                              style: TextStyle(
                                  color: Colors.blueGrey.shade700,
                                  fontSize: 12)),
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