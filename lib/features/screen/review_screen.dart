import 'package:flutter/material.dart';
import 'package:mcq_app/data/models/result_model.dart';
import '../../models/result_model.dart';

class ReviewScreen extends StatelessWidget {
  final List<QuestionResult> results;

  const ReviewScreen({super.key, required this.results});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Answers', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(10),
        itemCount: results.length,
        itemBuilder: (context, index) {
          final item = results[index];
          bool isCorrect = item.selectedAnswer == item.correctAnswer;

          return Card(
            elevation: 3,
            margin: const EdgeInsets.symmetric(vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Question Text ---
                  Text(
                    'Q${index + 1}: ${item.question}',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  
                  // --- User Answer ---
                  Row(
                    children: [
                      const Text('Your Answer: ', style: TextStyle(fontWeight: FontWeight.w500)),
                      Expanded(
                        child: Text(
                          item.selectedAnswer,
                          style: TextStyle(
                            color: isCorrect ? Colors.green : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Icon(
                        isCorrect ? Icons.check_circle : Icons.cancel,
                        color: isCorrect ? Colors.green : Colors.red,
                        size: 22,
                      ),
                    ],
                  ),

                  // --- Correct Answer (if wrong) ---
                  if (!isCorrect) ...[
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Text('Correct Answer: ', style: TextStyle(fontWeight: FontWeight.w500)),
                        Expanded(
                          child: Text(
                            item.correctAnswer,
                            style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ],

                  const Divider(height: 25, thickness: 1),

                  // ✅ SHINY EXPLANATION BOX
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.shade100),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.info_outline, size: 18, color: Colors.blueAccent),
                            SizedBox(width: 6),
                            Text(
                              "Explanation",
                              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.explanation, // Firebase se aayi hui detail[cite: 1]
                          style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}