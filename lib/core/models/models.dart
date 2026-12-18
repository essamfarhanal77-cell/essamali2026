class AcademicTrack {
  final int trackID;
  final String trackName;
  final String collegeName;
  final double minGpaForHonor;
  final String careerFields;
  final bool isActive;

  AcademicTrack({
    required this.trackID,
    required this.trackName,
    required this.collegeName,
    required this.minGpaForHonor,
    required this.careerFields,
    required this.isActive,
  });

  factory AcademicTrack.fromJson(Map<String, dynamic> j) => AcademicTrack(
        trackID: (j['trackID'] ?? j['TrackID'] ?? 0) as int,
        trackName: (j['trackName'] ?? j['TrackName'] ?? '').toString(),
        collegeName: (j['collegeName'] ?? j['CollegeName'] ?? '').toString(),
        minGpaForHonor: ((j['minGpaForHonor'] ?? j['MinGpaForHonor'] ?? 3.5) as num).toDouble(),
        careerFields: (j['careerFields'] ?? j['CareerFields'] ?? '').toString(),
        isActive: (j['isActive'] ?? j['IsActive'] ?? true) as bool,
      );

  Map<String, dynamic> toJson() => {
        'trackID': trackID,
        'trackName': trackName,
        'collegeName': collegeName,
        'minGpaForHonor': minGpaForHonor,
        'careerFields': careerFields,
        'isActive': isActive,
      };
}

class Graduate {
  final int graduateID;
  final String alumniCode;
  final String fullName;
  final String phone;
  final String email;
  final int trackID;
  final int graduationYear;
  final double gpa;
  final String skillsSummary;
  final String employmentStatus;
  final AcademicTrack? track;

  Graduate({
    required this.graduateID,
    required this.alumniCode,
    required this.fullName,
    required this.phone,
    required this.email,
    required this.trackID,
    required this.graduationYear,
    required this.gpa,
    required this.skillsSummary,
    required this.employmentStatus,
    this.track,
  });

  factory Graduate.fromJson(Map<String, dynamic> j) => Graduate(
        graduateID: (j['graduateID'] ?? j['GraduateID'] ?? 0) as int,
        alumniCode: (j['alumniCode'] ?? j['AlumniCode'] ?? '').toString(),
        fullName: (j['fullName'] ?? j['FullName'] ?? '').toString(),
        phone: (j['phone'] ?? j['Phone'] ?? '').toString(),
        email: (j['email'] ?? j['Email'] ?? '').toString(),
        trackID: (j['trackID'] ?? j['TrackID'] ?? 0) as int,
        graduationYear: (j['graduationYear'] ?? j['GraduationYear'] ?? 2026) as int,
        gpa: ((j['gpa'] ?? j['GPA'] ?? 3.2) as num).toDouble(),
        skillsSummary: (j['skillsSummary'] ?? j['SkillsSummary'] ?? '').toString(),
        employmentStatus: (j['employmentStatus'] ?? j['EmploymentStatus'] ?? 'باحث عن عمل').toString(),
        track: j['track'] is Map<String, dynamic> ? AcademicTrack.fromJson(j['track']) : null,
      );

  Map<String, dynamic> toJson() => {
        'graduateID': graduateID,
        'alumniCode': alumniCode,
        'fullName': fullName,
        'phone': phone,
        'email': email,
        'trackID': trackID,
        'graduationYear': graduationYear,
        'gpa': gpa,
        'skillsSummary': skillsSummary,
        'employmentStatus': employmentStatus,
        'isActive': true,
      };
}

class JobOpportunity {
  final int jobID;
  final String jobTitle;
  final String companyName;
  final String city;
  final String jobType;
  final double monthlySalary;
  final double requiredMinGpa;
  final int vacanciesCount;
  final String requirements;
  final bool isOpen;

  JobOpportunity({
    required this.jobID,
    required this.jobTitle,
    required this.companyName,
    required this.city,
    required this.jobType,
    required this.monthlySalary,
    required this.requiredMinGpa,
    required this.vacanciesCount,
    required this.requirements,
    required this.isOpen,
  });

  factory JobOpportunity.fromJson(Map<String, dynamic> j) => JobOpportunity(
        jobID: (j['jobID'] ?? j['JobID'] ?? 0) as int,
        jobTitle: (j['jobTitle'] ?? j['JobTitle'] ?? '').toString(),
        companyName: (j['companyName'] ?? j['CompanyName'] ?? '').toString(),
        city: (j['city'] ?? j['City'] ?? 'صنعاء').toString(),
        jobType: (j['jobType'] ?? j['JobType'] ?? 'دوام كامل').toString(),
        monthlySalary: ((j['monthlySalary'] ?? j['MonthlySalary'] ?? 0) as num).toDouble(),
        requiredMinGpa: ((j['requiredMinGpa'] ?? j['RequiredMinGpa'] ?? 2.5) as num).toDouble(),
        vacanciesCount: (j['vacanciesCount'] ?? j['VacanciesCount'] ?? 0) as int,
        requirements: (j['requirements'] ?? j['Requirements'] ?? '').toString(),
        isOpen: (j['isOpen'] ?? j['IsOpen'] ?? true) as bool,
      );

  Map<String, dynamic> toJson() => {
        'jobID': jobID,
        'jobTitle': jobTitle,
        'companyName': companyName,
        'city': city,
        'jobType': jobType,
        'monthlySalary': monthlySalary,
        'requiredMinGpa': requiredMinGpa,
        'vacanciesCount': vacanciesCount,
        'requirements': requirements,
        'isOpen': isOpen,
      };
}

class JobApplication {
  final int applicationID;
  final String appCode;
  final int graduateID;
  final int jobID;
  final String stage;
  final String coverNote;
  final String hrFeedback;
  final Graduate? graduate;
  final JobOpportunity? job;

  JobApplication({
    required this.applicationID,
    required this.appCode,
    required this.graduateID,
    required this.jobID,
    required this.stage,
    required this.coverNote,
    required this.hrFeedback,
    this.graduate,
    this.job,
  });

  factory JobApplication.fromJson(Map<String, dynamic> j) => JobApplication(
        applicationID: (j['applicationID'] ?? j['ApplicationID'] ?? 0) as int,
        appCode: (j['appCode'] ?? j['AppCode'] ?? '').toString(),
        graduateID: (j['graduateID'] ?? j['GraduateID'] ?? 0) as int,
        jobID: (j['jobID'] ?? j['JobID'] ?? 0) as int,
        stage: (j['stage'] ?? j['Stage'] ?? 'قيد المراجعة').toString(),
        coverNote: (j['coverNote'] ?? j['CoverNote'] ?? '').toString(),
        hrFeedback: (j['hrFeedback'] ?? j['HrFeedback'] ?? '').toString(),
        graduate: j['graduate'] is Map<String, dynamic> ? Graduate.fromJson(j['graduate']) : null,
        job: j['job'] is Map<String, dynamic> ? JobOpportunity.fromJson(j['job']) : null,
      );
}

class AppUser {
  final int userID;
  final String userName;
  final String role;
  final String permissions;
  final bool isActive;

  AppUser({
    required this.userID,
    required this.userName,
    required this.role,
    required this.permissions,
    required this.isActive,
  });

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        userID: (j['userID'] ?? j['UserID'] ?? 0) as int,
        userName: (j['userName'] ?? j['UserName'] ?? '').toString(),
        role: (j['role'] ?? j['Role'] ?? 'HrOfficer').toString(),
        permissions: (j['permissions'] ?? j['Permissions'] ?? '').toString(),
        isActive: (j['isActive'] ?? j['IsActive'] ?? true) as bool,
      );
}
