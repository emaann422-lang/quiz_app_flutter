import 'package:flutter/material.dart';
import 'dart:async';

void main() {
  runApp(const QuizApp());
}

class QuizApp extends StatelessWidget {
  const QuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quiz Master',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: Colors.blue,
        colorScheme: ColorScheme.fromSwatch().copyWith(
          secondary: Colors.purple,
        ),
      ),
      home: const WelcomeScreen(),
    );
  }
}

// ----------------- Welcome Screen -----------------
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                '🎯 Quiz Master',
                style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.blue),
              ),
              const SizedBox(height: 16),
              const Text(
                'Test your knowledge & sharpen your skills',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                icon: const Icon(Icons.play_arrow),
                label: const Text('Start Quiz'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(220, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SubjectSelectionScreen()));
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.info),
                label: const Text('Instructions'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  minimumSize: const Size(220, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () {
                  showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Instructions'),
                        content: const Text(
                            'Select a subject, answer 5 questions per quiz, each with 4 options. Timer: 20 sec per question.'),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('OK'))
                        ],
                      ));
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.exit_to_app),
                label: const Text('Exit'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey,
                  minimumSize: const Size(220, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ----------------- Subject Selection Screen -----------------
class SubjectSelectionScreen extends StatelessWidget {
  const SubjectSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final subjects = [
      {'name': 'Design & Analysis of Algorithms', 'color': Colors.red, 'icon': Icons.code},
      {'name': 'Operating System', 'color': Colors.green, 'icon': Icons.computer},
      {'name': 'Web Technologies', 'color': Colors.blue, 'icon': Icons.web},
      {'name': 'Mobile App Development', 'color': Colors.orange, 'icon': Icons.phone_android},
      {'name': 'Computer Organization', 'color': Colors.purple, 'icon': Icons.memory},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Select Subject'), backgroundColor: Colors.blue),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          itemCount: subjects.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, crossAxisSpacing: 16, mainAxisSpacing: 16),
          itemBuilder: (_, index) {
            final subject = subjects[index];
            return GestureDetector(
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => QuizScreen(subject: subject['name'] as String)));
              },
              child: Card(
                color: subject['color'] as Color,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 5,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(subject['icon'] as IconData, size: 50, color: Colors.white),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          subject['name'] as String,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ----------------- Quiz Data -----------------
class Question {
  String questionText;
  List<String> options;
  int correctIndex;

  Question({required this.questionText, required this.options, required this.correctIndex});
}

// Sample 5 questions for simplicity (can create separate per subject)
List<Question> sampleQuestions = [
  Question(
      questionText: 'What does CPU stand for?',
      options: ['Central Process Unit', 'Central Processing Unit', 'Computer Personal Unit', 'Control Processing Unit'],
      correctIndex: 1),
  Question(
      questionText: 'Which algorithm is used for sorting?',
      options: ['Bubble Sort', 'CPU Sort', 'Disk Sort', 'None'],
      correctIndex: 0),
  Question(
      questionText: 'HTML stands for?',
      options: ['HyperText Markup Language', 'HighText Machine Language', 'Hyperloop Text Markup Language', 'None'],
      correctIndex: 0),
  Question(
      questionText: 'Which OS is open-source?',
      options: ['Windows', 'MacOS', 'Linux', 'iOS'],
      correctIndex: 2),
  Question(
      questionText: 'RAM stands for?',
      options: ['Random Access Memory', 'Read Access Memory', 'Run Access Memory', 'Rapid Access Memory'],
      correctIndex: 0),
];

// ----------------- Quiz Screen -----------------
class QuizScreen extends StatefulWidget {
  final String subject;
  const QuizScreen({super.key, required this.subject});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int currentQuestion = 0;
  int score = 0;
  int? selectedOption;
  Timer? timer;
  int timeLeft = 20;

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  void startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        if (timeLeft > 0) {
          timeLeft--;
        } else {
          nextQuestion();
        }
      });
    });
  }

  void nextQuestion() {
    if (selectedOption == sampleQuestions[currentQuestion].correctIndex) {
      score++;
    }

    if (currentQuestion < sampleQuestions.length - 1) {
      setState(() {
        currentQuestion++;
        selectedOption = null;
        timeLeft = 20;
      });
    } else {
      timer?.cancel();
      Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => ResultScreen(score: score, total: sampleQuestions.length)));
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Question q = sampleQuestions[currentQuestion];

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.subject} - Q${currentQuestion + 1}/5'),
        backgroundColor: Colors.blue,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(5),
          child: LinearProgressIndicator(
            value: (currentQuestion + 1) / 5,
            color: Colors.purple,
            backgroundColor: Colors.grey[300],
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(q.questionText, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
            const SizedBox(height: 20),
            ...List.generate(4, (index) {
              return Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  title: Text(q.options[index], style: const TextStyle(fontSize: 18)),
                  leading: Radio<int>(
                    value: index,
                    groupValue: selectedOption,
                    onChanged: (val) {
                      setState(() {
                        selectedOption = val;
                      });
                    },
                  ),
                ),
              );
            }),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                onPressed: selectedOption == null ? null : nextQuestion,
                child: const Text('Next'),
                style: ElevatedButton.styleFrom(
                    minimumSize: const Size(150, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
              ),
            ),
            const SizedBox(height: 10),
            Text('Time Left: $timeLeft s', textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}

// ----------------- Result Screen -----------------
class ResultScreen extends StatelessWidget {
  final int score;
  final int total;
  const ResultScreen({super.key, required this.score, required this.total});

  @override
  Widget build(BuildContext context) {
    double percentage = (score / total) * 100;
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🎉 Quiz Completed!', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.blue)),
              const SizedBox(height: 20),
              Text('Score: $score/$total (${percentage.toStringAsFixed(0)}%)', style: const TextStyle(fontSize: 24)),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                icon: const Icon(Icons.replay),
                label: const Text('Retake Quiz'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(220, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () {
                  Navigator.pushReplacement(context,
                      MaterialPageRoute(builder: (_) => QuizScreen(subject: 'Retake')));
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.list),
                label: const Text('Choose Another Subject'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(220, 50),
                  backgroundColor: Colors.purple,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () {
                  Navigator.pushReplacement(context,
                      MaterialPageRoute(builder: (_) => const SubjectSelectionScreen()));
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.exit_to_app),
                label: const Text('Exit'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(220, 50),
                  backgroundColor: Colors.grey,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}