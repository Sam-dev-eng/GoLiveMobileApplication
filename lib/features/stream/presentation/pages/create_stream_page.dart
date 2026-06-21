import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/stream_controller.dart';
import 'stream_lobby_page.dart';

class CreateStreamPage extends StatefulWidget {
  const CreateStreamPage({super.key});

  @override
  State<CreateStreamPage> createState() => _CreateStreamPageState();
}

class _CreateStreamPageState extends State<CreateStreamPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  String? _selectedCategory;
  String _selectedStreamType = 'SCREEN_SHARE';

  final List<String> _categories = [
    'Gaming',
    'Music',
    'Talk Shows',
    'Education',
    'Technology',
    'Other',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final title = _titleController.text.trim();
    final category = _selectedCategory;
    final streamType = _selectedStreamType;

    final controller = context.read<StreamController>();
    final stream = await controller.createStream(
      title: title,
      category: category,
      streamType: streamType,
    );
    if (!mounted || stream == null) return;

    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const StreamLobbyPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final streamState = context.watch<StreamController>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'GoLive Studio',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Launch a new stream',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Configure your stream details to go live instantly.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 28),

              // Title
              Text(
                'STREAM TITLE',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: const Color(0xFF9333EA),
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  hintText: 'e.g., Chill Friday gaming session!',
                  border: OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF9333EA), width: 2),
                  ),
                  prefixIcon: Icon(Icons.title_rounded),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Title must not be empty';
                  }
                  if (value.trim().length < 3) {
                    return 'Title must be at least 3 characters long';
                  }
                  if (value.trim().length > 100) {
                    return 'Title must not exceed 100 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Category
              Text(
                'STREAM CATEGORY',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: const Color(0xFF9333EA),
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                hint: const Text('Select category (optional)'),
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF9333EA), width: 2),
                  ),
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: _categories.map((category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value;
                  });
                },
              ),
              const SizedBox(height: 20),

              // Stream Type Choice
              Text(
                'BROADCAST TYPE',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: const Color(0xFF9333EA),
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment<String>(
                    value: 'SCREEN_SHARE',
                    label: Text('Screen Share'),
                    icon: Icon(Icons.phonelink_ring_rounded),
                  ),
                  ButtonSegment<String>(
                    value: 'CAMERA',
                    label: Text('Camera Feed'),
                    icon: Icon(Icons.videocam_rounded),
                  ),
                ],
                selected: {_selectedStreamType},
                onSelectionChanged: (Set<String> newSelection) {
                  setState(() {
                    _selectedStreamType = newSelection.first;
                  });
                },
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: const Color(0xFF9333EA),
                  selectedForegroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 36),

              // Action button
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF9333EA),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: streamState.loading ? null : _create,
                child: streamState.loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'Create Stream',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),

              if (streamState.error != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    streamState.error!,
                    style: const TextStyle(color: Colors.redAccent),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
