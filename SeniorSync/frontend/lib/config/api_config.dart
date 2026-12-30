/// Centralized API endpoint and timeout configuration for SeniorSync.
///
/// - Use [emulatorBaseUrl] (`10.0.2.2`) when running on an Android Emulator.
/// - Use [physicalDeviceBaseUrl] (your PC's Wi-Fi LAN IP) on a physical Android phone.
/// - Use [localhostBaseUrl] when testing on desktop or web on the same machine.
class ApiConfig {
  static const String emulatorBaseUrl = 'http://10.0.2.2:3000/api';
  static const String physicalDeviceBaseUrl = 'http://10.145.48.179:3000/api';
  static const String localhostBaseUrl = 'http://127.0.0.1:3000/api';

  /// Default base URL targets this laptop's LAN IP so physical Android devices
  /// on the same Wi-Fi connect immediately; switch to [emulatorBaseUrl] with
  /// one tap inside the Server dialog when using the Android Emulator.
  static const String defaultBaseUrl = physicalDeviceBaseUrl;

  /// Separate connection, send, and receive timeouts for fast, accurate errors.
  /// Auth requests use up to 12s so slower Wi-Fi / MongoDB Atlas startup does
  /// not falsely trigger "Unable to reach the server" during registration.
  static const Duration connectTimeout = Duration(seconds: 8);
  static const Duration sendTimeout = Duration(seconds: 8);
  static const Duration receiveTimeout = Duration(seconds: 12);
  static const Duration healthCheckTimeout = Duration(seconds: 6);
}
