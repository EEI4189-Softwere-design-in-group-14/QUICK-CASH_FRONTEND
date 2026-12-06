/// UI-only example records based on the 13-page design reference.
/// Never send demo identifiers or these records to production APIs.
class ManagerDemoData {
  static const dashboard = <String, dynamic>{
    'totalBorrowers': 11,
    'pendingBorrowers': 0,
    'totalLoans': 6,
    'pendingLoans': 0,
    'activeLoans': 2,
    'completedLoans': 0,
    'totalDisbursed': 30000,
    'totalCollected': 1300,
    'totalOutstanding': 28700,
  };

  static const borrowers = <Map<String, dynamic>>[
    {'borrowerId': 90001, 'borrowerCode': 'DEMO-B01', 'fullName': 'Dilani Jayasuriya', 'nic': '*****1205', 'address': 'Galle', 'status': 'APPROVED', 'demoState': 'OVERDUE', 'demoCollector': 'Collector 1', 'demoNextDue': '3 Dec · LKR 200'},
    {'borrowerId': 90002, 'borrowerCode': 'DEMO-B02', 'fullName': 'Rohan Wickramasinghe', 'nic': '*****7730', 'address': 'Galle', 'status': 'APPROVED', 'demoState': 'ON_TRACK', 'demoCollector': 'Collector 2', 'demoNextDue': '4 Dec · LKR 250'},
    {'borrowerId': 90003, 'borrowerCode': 'DEMO-B03', 'fullName': 'Sanduni Silva', 'nic': '*****1205', 'address': 'Galle', 'status': 'APPROVED', 'demoState': 'UNASSIGNED', 'demoCollector': 'Unassigned'},
    {'borrowerId': 90004, 'borrowerCode': 'DEMO-B04', 'fullName': 'Nimali Perera', 'nic': '*****4821', 'address': 'Galle', 'status': 'PENDING', 'demoState': 'PENDING_KYC'},
    {'borrowerId': 90005, 'borrowerCode': 'DEMO-B05', 'fullName': 'Kasun Fernando', 'nic': '*****7730', 'address': 'Unawatuna', 'status': 'PENDING', 'demoState': 'PENDING_KYC'},
  ];

  static const loans = <Map<String, dynamic>>[
    {'loanId': 90001, 'loanCode': 'DEMO-L01', 'borrowerId': 90001, 'borrowerCode': 'DEMO-B01', 'borrowerName': 'Dilani Jayasuriya', 'requestedAmount': 10000, 'approvedAmount': 10000, 'outstandingBalance': 9200, 'status': 'ACTIVE', 'repaymentMonths': 2, 'guarantorFullName': 'Mahesh Jayasuriya', 'demoCollector': 'Collector 1', 'demoPenalty': 150, 'demoDue': '3 Dec · LKR 200'},
    {'loanId': 90002, 'loanCode': 'DEMO-L02', 'borrowerId': 90002, 'borrowerCode': 'DEMO-B02', 'borrowerName': 'Rohan Wickramasinghe', 'requestedAmount': 20000, 'approvedAmount': 20000, 'outstandingBalance': 19500, 'status': 'ACTIVE', 'repaymentMonths': 2, 'demoCollector': 'Collector 2', 'demoPenalty': 50},
    {'loanId': 90003, 'loanCode': 'DEMO-L03', 'borrowerId': 90003, 'borrowerCode': 'DEMO-B03', 'borrowerName': 'Sanduni Silva', 'requestedAmount': 20000, 'approvedAmount': 20000, 'status': 'APPROVED', 'repaymentMonths': 2},
    {'loanId': 90004, 'loanCode': 'DEMO-L04', 'borrowerId': 90004, 'borrowerCode': 'DEMO-B04', 'borrowerName': 'Nimali Perera', 'requestedAmount': 15000, 'status': 'PENDING', 'repaymentMonths': 2, 'purpose': 'Small business stock', 'guarantorFullName': 'Mahesh Perera'},
    {'loanId': 90005, 'loanCode': 'DEMO-L05', 'borrowerId': 90005, 'borrowerCode': 'DEMO-B05', 'borrowerName': 'Kasun Fernando', 'requestedAmount': 10000, 'status': 'PENDING', 'repaymentMonths': 2},
  ];

  static const payments = <Map<String, dynamic>>[
    {'loanId': 90001, 'loanCode': 'DEMO-L01', 'amount': 200, 'paymentDate': '2026-11-29', 'collector': 'Collector 1'},
    {'loanId': 90001, 'loanCode': 'DEMO-L01', 'amount': 200, 'paymentDate': '2026-11-28', 'collector': 'Collector 1'},
    {'loanId': 90001, 'loanCode': 'DEMO-L01', 'amount': 200, 'paymentDate': '2026-11-27', 'collector': 'Collector 1'},
  ];
}
