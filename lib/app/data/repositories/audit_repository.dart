import '../models/models.dart';

/// Single entry point the UI uses for data.
///
/// [MockAuditRepository] implements this with in-memory sample data. When the
/// backend is ready, add an `ApiAuditRepository` that uses `ApiClient` and
/// register it in `main.dart` instead — no controller or view has to change.
abstract class AuditRepository {
  // Schedule & news
  Future<List<AuditSchedule>> fetchSchedules();
  Future<AuditSchedule> respondToSchedule(String id, {required bool accept, String? remark});
  Future<List<NewsItem>> fetchNews();

  // Projects & units
  Future<List<AuditProject>> fetchProjects();
  Future<AuditProject> downloadProject(String projectId);
  Future<List<ProductionUnit>> fetchProductionUnits(String projectId);
  Future<List<ProcessingUnit>> fetchProcessingUnits(String projectId);
  Future<ProcessingUnit> getProcessingUnit(String id);

  // Farmers
  Future<List<Farmer>> fetchFarmers(String projectId, String unitCode);
  Future<Farmer> getFarmer(String id);

  /// Organic System Plan summary for a farmer or processing unit (a paragraph).
  Future<String> fetchOsp(String subjectId);
  Future<Farmer> setFarmerFlags(String id, {bool? audited, bool? selected});

  // Field records (shared by farmers and processing units)
  List<NoteCategory> get noteCategories;
  Future<List<AuditNote>> fetchNotes(String subjectId);
  Future<AuditNote> saveNote(AuditNote note);
  Future<List<FieldSample>> fetchSamples(String subjectId);
  Future<FieldSample> saveSample(FieldSample sample);
  Future<List<FieldPhoto>> fetchPhotos(String subjectId);
  Future<FieldPhoto> savePhoto(FieldPhoto photo);
  Future<GeoPoint?> getLocation(String subjectId);
  Future<void> saveLocation(String subjectId, GeoPoint point);
  Future<LandRecord> getLand(String subjectId);
  Future<void> saveLand(String subjectId, LandRecord land);

  // Leave
  Future<List<LeaveRequest>> fetchLeaves();
  Future<LeaveRequest> applyLeave(LeaveRequest request);

  /// Tells the backend where the auditor is working today.
  Future<void> updateWorkLocation(WorkLocation location);

  // Sync
  Future<void> uploadPending();

  /// Sends the app's error log to the backend so support can look into problems.
  Future<void> uploadErrorLog();
}
