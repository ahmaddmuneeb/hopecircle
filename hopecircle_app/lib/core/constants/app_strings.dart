class AppStrings {
  AppStrings._();

  static const String appName = 'HopeCircle';
  static const String tagline = 'Connecting Hearts, Changing Lives';

  // Auth
  static const String login = 'Login';
  static const String register = 'Register';
  static const String email = 'Email Address';
  static const String password = 'Password';
  static const String confirmPassword = 'Confirm Password';
  static const String fullName = 'Full Name';
  static const String phoneNumber = 'Phone Number';
  static const String cnic = 'CNIC Number';
  static const String forgotPassword = 'Forgot Password?';
  static const String dontHaveAccount = "Don't have an account? ";
  static const String alreadyHaveAccount = 'Already have an account? ';
  static const String signUp = 'Sign Up';
  static const String signIn = 'Sign In';
  static const String logout = 'Logout';

  // Roles
  static const String selectRole = 'Select Your Role';
  static const String roleDescription =
      'Choose how you want to participate in HopeCircle';
  static const String donor = 'Donor';
  static const String recipient = 'Recipient';
  static const String admin = 'Admin';
  static const String donorDescription =
      'I want to donate and help those in need';
  static const String recipientDescription =
      'I need financial assistance for my case';

  // Cases
  static const String browseCases = 'Browse Cases';
  static const String submitCase = 'Submit Your Case';
  static const String caseTitle = 'Case Title';
  static const String caseDescription = 'Describe Your Situation';
  static const String amountNeeded = 'Amount Needed (PKR)';
  static const String uploadDocuments = 'Upload Supporting Documents';
  static const String uploadProfilePhoto = 'Upload Profile Photo';
  static const String caseCategory = 'Category';
  static const String submitForReview = 'Submit for Review';
  static const String caseSubmitted = 'Case Submitted Successfully';
  static const String aiVerifying = 'AI is verifying your documents...';

  // Categories
  static const List<String> caseCategories = [
    'Medical Emergency',
    'Education',
    'Food & Basic Needs',
    'Natural Disaster',
    'Orphan Support',
    'Widow Support',
    'Disability Support',
    'Other',
  ];

  // Donation
  static const String donate = 'Donate Now';
  static const String donationAmount = 'Donation Amount (PKR)';
  static const String transferDetails = 'Transfer Details';
  static const String transactionId = 'Transaction ID / Reference Number';
  static const String confirmDonation = 'Confirm Donation';
  static const String donationHistory = 'Donation History';
  static const String totalDonated = 'Total Donated';
  static const String casesSupported = 'Cases Supported';

  // Confirmation
  static const String confirmReceipt = 'Confirm Receipt';
  static const String enterOtp = 'Enter Confirmation Code';
  static const String takeSelfie = 'Take a Selfie to Confirm';
  static const String verifyReceipt = 'Verify Receipt';
  static const String receiptConfirmed = 'Receipt Confirmed!';

  // Status
  static const String pending = 'Pending';
  static const String aiReview = 'AI Review';
  static const String adminReview = 'Admin Review';
  static const String verified = 'Verified';
  static const String funded = 'Funded';
  static const String completed = 'Completed';
  static const String rejected = 'Rejected';

  // Admin
  static const String adminDashboard = 'Admin Dashboard';
  static const String pendingCases = 'Pending Cases';
  static const String verifiedCases = 'Verified Cases';
  static const String totalDonations = 'Total Donations';
  static const String totalUsers = 'Total Users';
  static const String approveCases = 'Approve';
  static const String rejectCase = 'Reject';
  static const String aiReport = 'AI Analysis Report';

  // Payment
  static const String bankName = 'HBL Pakistan';
  static const String accountTitle = 'HopeCircle Foundation';
  static const String accountNumber = '0123-4567890-03';
  static const String ibanNumber = 'PK36HABB0000123456789003';
  static const String easypaisa = 'EasyPaisa: 0300-1234567';
  static const String jazzcash = 'JazzCash: 0301-1234567';

  // Errors
  static const String required = 'This field is required';
  static const String invalidEmail = 'Please enter a valid email';
  static const String passwordTooShort = 'Password must be at least 8 characters';
  static const String passwordsDoNotMatch = 'Passwords do not match';
  static const String invalidCnic = 'Enter valid CNIC (e.g. 12345-1234567-1)';
  static const String invalidPhone = 'Enter valid Pakistani phone number';
  static const String networkError = 'No internet connection';
  static const String serverError = 'Something went wrong. Please try again';
}
