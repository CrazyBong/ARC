import 'package:http/http.dart' as http;
import '../../data/models/task_model.dart';

class CalendarService {
  static final CalendarService _instance = CalendarService._internal();
  factory CalendarService() => _instance;

  CalendarService._internal();

  Future<bool> signIn() async {
    // Temporarily disabled due to Flutter SDK/google_sign_in version mismatch in 3.41.x
    return false;
  }

  Future<void> syncTask(TaskModel task) async {
    // Temporarily disabled to allow APK build
  }

  Future<void> desyncTask(TaskModel task) async {
    // Temporarily disabled to allow APK build
  }
}

class GoogleAuthClient extends http.BaseClient {
  final Map<String, String> _headers;
  final http.Client _client = http.Client();

  GoogleAuthClient(this._headers);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers.addAll(_headers);
    return _client.send(request);
  }

  @override
  void close() {
    _client.close();
    super.close();
  }
}
