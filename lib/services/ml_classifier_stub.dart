class MLClassifierService {
  Future<void> initialize() async {}

  Future<Map<String, dynamic>> classifyImage(String imagePath) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return {
      'label': 'Tomato___Early_blight',
      'confidence': 88.5,
    };
  }

  void dispose() {}
}
