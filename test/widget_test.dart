import 'package:emath_app/features/jobs/job_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('jungle catalog has 13 jobs', () {
    expect(jungleJobs.length, 13);
  });
}
