// class FirestorePaths {
//   static const String root = "history";

//   static String chapters(String subjectId) =>
//       "$root/$subjectId/chapters";

//   static String levels(String subjectId, String chapterId) =>
//       "$root/$subjectId/chapters/$chapterId/levels";

//   static String questions(
//     String subjectId,
//     String chapterId,
//     String levelId,
//   ) =>
//       "$root/$subjectId/chapters/$chapterId/levels/$levelId/questions";
// }



class FirestorePaths {
  static const String root = "history";

  static String chapters(String subjectId) =>
      "$root/$subjectId/chapters";

  static String levels(String subjectId, String chapterId) =>
      "$root/$subjectId/chapters/$chapterId/levels";
      
  static String questions(String subjectId, String chapterId, String levelId) =>
      "$root/$subjectId/chapters/$chapterId/levels/$levelId/questions";


  static String question(String subjectId, String chapterId, String levelId, String questionId) => 
      "${questions(subjectId, chapterId, levelId)}/$questionId";
  
}