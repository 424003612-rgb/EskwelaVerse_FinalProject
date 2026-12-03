// File overview: Screens/Write Review Sheet. This file contains the UI or logic for this part of EskwelaVerse.

import 'package:material_ui/material_ui.dart';

import '../models/school.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

/// Opens the "Write a Review" dialog. Returns true when a review was
/// submitted (the review is already saved in AppState).
Future<bool> showWriteReviewDialog(BuildContext context, School school) async {
  final bool? submitted = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) => _WriteReviewDialog(school: school),
  );
  return submitted ?? false;
}

// _WriteReviewDialog groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _WriteReviewDialog extends StatefulWidget {
  const _WriteReviewDialog({required this.school});

  final School school;

  @override
  // Creates the mutable State object used to manage this widget’s interactive UI.
  State<_WriteReviewDialog> createState() => _WriteReviewDialogState();
}

// _WriteReviewDialogState groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _WriteReviewDialogState extends State<_WriteReviewDialog> {
  final TextEditingController _text = TextEditingController();
  int _rating = 0;
  String? _error;
  bool _photoHint = false;

  @override
  // Releases controllers or animation resources when this widget is removed.
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  // Checks the rating and review text before submitting the review to AppState.
  void _submit() {
    if (_rating == 0) {
      setState(() => _error = 'Please tap a star to rate this school.');
      return;
    }
    if (_text.text.trim().length < 3) {
      setState(
        () => _error = 'Please share a few words about your experience.',
      );
      return;
    }
    AppScope.read(
      context,
    ).addReview(schoolId: widget.school.id, rating: _rating, text: _text.text);
    Navigator.pop(context, true);
  }

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;

    return Dialog(
      backgroundColor: p.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 8, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Write a Review',
                          style: TextStyle(
                            color: p.text,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context, false),
                        icon: Icon(Icons.close, color: p.muted),
                        tooltip: 'Close',
                      ),
                    ],
                  ),
                  Text(
                    widget.school.name,
                    style: TextStyle(color: p.muted, fontSize: 15),
                  ),
                  Text(
                    widget.school.location,
                    style: TextStyle(color: p.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: List.generate(5, (int index) {
                      final bool filled = index < _rating;
                      return GestureDetector(
                        onTap: () => setState(() {
                          _rating = index + 1;
                          _error = null;
                        }),
                        child: Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Icon(
                            filled
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: 40,
                            color: filled ? AppColors.amber : p.muted,
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: p.border),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _text,
                    minLines: 4,
                    maxLines: 6,
                    maxLength: 500,
                    style: TextStyle(color: p.text, fontSize: 15),
                    onChanged: (_) {
                      if (_error != null) {
                        setState(() => _error = null);
                      }
                    },
                    decoration: InputDecoration(
                      hintText: 'Share your experience...',
                      hintStyle: TextStyle(color: p.muted),
                      filled: true,
                      fillColor: p.background,
                      counterStyle: TextStyle(color: p.muted),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: p.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: p.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: p.primary),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Dashed "Add Photos/Videos" (placeholder: no image_picker).
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => setState(() => _photoHint = true),
                    child: CustomPaint(
                      painter: _DashedBorderPainter(color: p.border),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.image_outlined, color: p.muted),
                            const SizedBox(width: 8),
                            Text(
                              'Add Photos/Videos',
                              style: TextStyle(color: p.muted, fontSize: 15),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (_photoHint)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Photo and video upload is coming soon.',
                        style: TextStyle(color: p.muted, fontSize: 12),
                      ),
                    ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        _error!,
                        style: const TextStyle(
                          color: AppColors.red,
                          fontSize: 13,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Divider(height: 1, color: p.border),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, false),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        side: BorderSide(color: p.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text('Cancel', style: TextStyle(color: p.text)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        backgroundColor: AppColors.navy,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Submit Review'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dashed rounded rectangle border.
class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color});

  final Color color;

  @override
  // Draws the custom visual elements on the canvas using the current size and animation state.
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final Path path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(14)),
      );

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + 6), paint);
        distance += 10;
      }
    }
  }

  @override
  // Tells Flutter whether changes to the painter’s inputs require another paint pass.
  bool shouldRepaint(_DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}
