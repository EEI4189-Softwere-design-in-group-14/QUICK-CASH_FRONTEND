# QuickCash - Frontend UI Test Cases

## 1. Project Information

- Project: QuickCash - Smart Loan Management System
- Group: 14
- Frontend Technology: Flutter and Dart
- Responsibility: Testing and Documentation

## 2. Testing Objective

Verify the usability, functionality, navigation,
input validation and responsiveness of the QuickCash
mobile application.

## 3. Authentication Testing

| ID | Test Scenario | Expected Result |
|---|---|---|
| UI-01 | Open login screen | Login form displayed |
| UI-02 | Enter valid credentials | Correct dashboard displayed |
| UI-03 | Enter invalid credentials | Error message displayed |
| UI-04 | Submit empty login form | Validation message displayed |
| UI-05 | Logout from application | Login screen displayed |

## 4. Borrower Interface Testing

| ID | Test Scenario | Expected Result |
|---|---|---|
| UI-06 | Open registration screen | Registration form displayed |
| UI-07 | Register borrower | Registration completed |
| UI-08 | Open borrower dashboard | Dashboard data displayed |
| UI-09 | Submit loan application | Application submitted |
| UI-10 | Enter guarantor details | Guarantor details accepted |
| UI-11 | View loan details | Correct loan details displayed |
| UI-12 | View repayment schedule | Installment details displayed |
| UI-13 | View payment history | Payment records displayed |

## 5. Manager Interface Testing

| ID | Test Scenario | Expected Result |
|---|---|---|
| UI-14 | Open manager dashboard | Dashboard statistics displayed |
| UI-15 | Review borrower application | Borrower details displayed |
| UI-16 | Approve loan application | Loan status updated |
| UI-17 | Disburse approved loan | Loan activated |
| UI-18 | Assign collector | Assignment completed |
| UI-19 | Open manager reports | Report data displayed |
| UI-20 | Open bank reconciliation | Reconciliation screen displayed |

## 6. Collector Interface Testing

| ID | Test Scenario | Expected Result |
|---|---|---|
| UI-21 | Open collector dashboard | Collector information displayed |
| UI-22 | Search borrower | Matching borrowers displayed |
| UI-23 | View assigned loans | Assigned loans displayed |
| UI-24 | Record daily payment | Payment confirmation displayed |
| UI-25 | Enter invalid payment amount | Validation error displayed |
| UI-26 | Generate PDF receipt | Receipt available |
| UI-27 | Record payment offline | Pending payment saved |
| UI-28 | Restore network connection | Pending payment synchronized |

## 7. Usability and Error Handling

| ID | Test Scenario | Expected Result |
|---|---|---|
| UI-29 | Navigate between screens | Navigation works correctly |
| UI-30 | Use back button | Previous screen displayed |
| UI-31 | Backend unavailable | Appropriate error message displayed |
| UI-32 | API request loading | Loading indicator displayed |
| UI-33 | Display empty dataset | Appropriate empty state displayed |
| UI-34 | Test screen responsiveness | No content overflow |
| UI-35 | Verify role-based navigation | Only authorized features displayed |

## 8. Test Execution

Actual results must be recorded with execution dates,
tester names and supporting screenshots.

Test Status: PASS, FAIL, BLOCKED or NOT RUN.
