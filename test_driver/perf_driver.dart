import 'package:integration_test/integration_test_driver.dart';

/// Flutter Driver entrypoint for running profile-mode integration benchmarks:
/// `flutter drive --driver=test_driver/perf_driver.dart --target=integration_test/large_library_perf_test.dart --profile`
Future<void> main() => integrationDriver();
