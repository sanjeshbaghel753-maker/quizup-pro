import 'package:share_plus/share_plus.dart';

class ShareHelper {
  static void shareApp() {
    const String appLink = "https://play.google.com/store/apps/details?id=com.your.package.name"; // Apna Play Store link yahan dalein
    const String message = 
        "Hey! Check out this amazing MCQ App 'QuizUp Pro'. 🏆\n\n"
        "Maine yahan bahut saare levels clear kiye hain. Kya tum mujhe hara sakte ho? 💪\n\n"
        "Download Now: $appLink";

    // ignore: deprecated_member_use
    Share.share(message, subject: "Challenge from QuizUp Pro");
  }

  // Result screen par score share karne ke liye
  static void shareScore(int score) {
    // ignore: deprecated_member_use
    Share.share(
      "Maine QuizUp Pro app par $score points score kiye hain! ✨ Kya tum mera record tod sakte ho? 🚀",
    );
  }
}