import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_optimization_app/views/add_images/add_image.dart';
import 'package:image_optimization_app/views/home/home_view_model.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    // Load the first batch when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeViewModel>().fetchImages();
    });

    // Listen to scroll position
    _scrollController.addListener(() {
      final position = _scrollController.position;
      // When user reaches 90% of the scrollable area, fetch more
      if (position.pixels >= position.maxScrollExtent * 0.9) {
        context.read<HomeViewModel>().fetchMoreImages();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Image Caching'),
        backgroundColor: Colors.greenAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.clear_all),
            onPressed: () async {
              await context.read<HomeViewModel>().clearCache();
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Cache cleared')));
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddImage()),
          );
          if (mounted) {
            context.read<HomeViewModel>().fetchImages();
          }
        },
        child: const Icon(Icons.add),
      ),
      body: Consumer<HomeViewModel>(
        builder: (context, vm, child) {
          if (vm.images.isEmpty && vm.isLoadingMore) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }

          if (vm.images.isEmpty) {
            return const Center(child: Text('No Images Found'));
          }

          return GridView.builder(
            controller: _scrollController,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
            ),
            // +1 to show a loading spinner at the bottom while fetching
            itemCount: vm.images.length + (vm.isLoadingMore ? 1 : 0),
            itemBuilder: (context, index) {
              // Last item slot — show spinner while loading next batch
              if (index == vm.images.length) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(8.0),
                    child: CircularProgressIndicator.adaptive(),
                  ),
                );
              }

              return Padding(
                padding: const EdgeInsets.all(5),
                child: CachedNetworkImage(
                  imageUrl: vm.images[index]['thumbnailUrl'],
                  fit: BoxFit.cover,
                  memCacheWidth: 200, // memory optimization
                  placeholder: (context, url) =>
                      const Center(child: CircularProgressIndicator()),
                  errorWidget: (context, url, error) =>
                      const Icon(Icons.broken_image),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
