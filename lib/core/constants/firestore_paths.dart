class FirestorePaths {
  static const categories = "categories";

  static String levels(String categoryId) =>
      "categories/$categoryId/levels";

  static String questions(String categoryId, String levelId) =>
      "categories/$categoryId/levels/$levelId/questions";
}