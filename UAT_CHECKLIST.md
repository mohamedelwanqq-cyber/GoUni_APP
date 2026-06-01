# GoUni - User Acceptance Testing (UAT) Checklist

**Project:** GoUni Flutter + Firebase Application
**UAT Start Date:** May 31, 2026
**UAT End Date:** TBD
**Testers:** [To be assigned]
**Status:** In Progress

---

## UAT Overview

This checklist is used to verify that the GoUni application meets all user requirements and is ready for production deployment.

---

## A. Student User Testing

### Registration & Authentication
- [ ] **Can register with email**
  - [ ] Enter valid email address
  - [ ] Receive OTP code via email
  - [ ] Enter OTP code correctly
  - [ ] Verify successful registration
  - [ ] Navigate to profile completion screen

- [ ] **Can receive OTP code**
  - [ ] Code arrives within 10 seconds
  - [ ] Code is 6 digits
  - [ ] Code is valid for 10 minutes
  - [ ] Code can be resent after 60 seconds

- [ ] **Can verify code**
  - [ ] Correct code verification succeeds
  - [ ] Incorrect code shows error message
  - [ ] Expired code shows error message
  - [ ] 3 failed attempts block verification

- [ ] **Can complete profile**
  - [ ] Enter quadruple name (first, father, grandfather, family)
  - [ ] Enter high school score (0-100)
  - [ ] Enter phone number (Egypt format)
  - [ ] Enter national ID (14 digits)
  - [ ] Select governorate from dropdown
  - [ ] Select city from dropdown
  - [ ] Upload profile photo (optional)
  - [ ] Save profile successfully
  - [ ] Navigate to student dashboard

- [ ] **Can track application status**
  - [ ] View application status
  - [ ] See completion percentage
  - [ ] View submitted documents
  - [ ] View payment status
  - [ ] Receive status updates

- [ ] **Can logout**
  - [ ] Click logout button
  - [ ] Confirm logout
  - [ ] Navigate to login screen
  - [ ] Session cleared

- [ ] **Can access offline (cached data)**
  - [ ] View cached universities offline
  - [ ] View cached profile offline
  - [ ] Show offline indicator
  - [ ] Sync data when online

### University Search & Application
- [ ] **Can view universities**
  - [ ] Universities list loads
  - [ ] University cards display correctly
  - [ ] University images load
  - [ ] University details visible

- [ ] **Can search universities**
  - [ ] Search by name
  - [ ] Search by city
  - [ ] Search by type (أهلية, خاصة, دولية)
  - [ ] Search results accurate
  - [ ] Search performance < 1 second

- [ ] **Can submit application**
  - [ ] Select university
  - [ ] Select major
  - [ ] View major details
  - [ ] Submit application
  - [ ] Receive confirmation
  - [ ] View application in dashboard

### Document Upload
- [ ] **Can upload documents**
  - [ ] Upload national ID
  - [ ] Upload high school certificate
  - [ ] Upload other required documents
  - [ ] File size limit enforced (10MB)
  - [ ] File type validation (PDF, images)
  - [ ] Upload progress indicator
  - [ ] Upload success message
  - [ ] View uploaded documents

### Payment
- [ ] **Can view payments**
  - [ ] View payment list
  - [ ] View payment details
  - [ ] View payment status
  - [ ] View payment history

- [ ] **Can submit payment**
  - [ ] Select payment method (فوري, إنستا باي, فودافون كاش)
  - [ ] Enter payment reference
  - [ ] Upload receipt
  - [ ] Submit payment
  - [ ] Receive confirmation
  - [ ] View payment status

### Chat
- [ ] **Can send messages**
  - [ ] Open chat screen
  - [ ] Type message
  - [ ] Send message
  - [ ] View sent message
  - [ ] Receive reply

- [ ] **Can view message history**
  - [ ] View all messages
  - [ ] Scroll through history
  - [ ] Search messages

---

## B. Admin User Testing

### Authentication
- [ ] **Can login**
  - [ ] Enter admin email
  - [ ] Enter admin password
  - [ ] Login successfully
  - [ ] Navigate to admin dashboard

### Student Management
- [ ] **Can view student applications**
  - [ ] View all applications
  - [ ] View pending applications
  - [ ] View assigned applications
  - [ ] View reviewed applications
  - [ ] Real-time updates working

- [ ] **Can filter requests**
  - [ ] Filter by status
  - [ ] Filter by assigned
  - [ ] Filter by date
  - [ ] Filter results accurate

- [ ] **Can update status**
  - [ ] Assign student to self
  - [ ] Change application status
  - [ ] Add notes
  - [ ] Status updates reflected in real-time

- [ ] **Can view student details**
  - [ ] View student profile
  - [ ] View student documents
  - [ ] View student payments
  - [ ] View student applications
  - [ ] Edit student information

- [ ] **Can search students**
  - [ ] Search by name
  - [ ] Search by email
  - [ ] Search by phone
  - [ ] Search by national ID
  - [ ] Search results accurate

### Payment Verification
- [ ] **Can view payments**
  - [ ] View all payments
  - [ ] View pending payments
  - [ ] View approved payments
  - [ ] View rejected payments
  - [ ] Real-time updates working

- [ ] **Can approve payment**
  - [ ] View payment details
  - [ ] Verify receipt
  - [ ] Approve payment
  - [ ] Add notes
  - [ ] Notification sent to student

- [ ] **Can reject payment**
  - [ ] View payment details
  - [ ] Reject payment
  - [ ] Add rejection reason
  - [ ] Notification sent to student

### Urgent Requests
- [ ] **Can view urgent requests**
  - [ ] View all urgent requests
  - [ ] View pending requests
  - [ ] View handled requests
  - [ ] Real-time updates working

- [ ] **Can mark request as handled**
  - [ ] View request details
  - [ ] Mark as handled
  - [ ] Add notes
  - [ ] Notification sent to student

### Reports
- [ ] **Can download reports**
  - [ ] Download student report
  - [ ] Download payment report
  - [ ] Download application report
  - [ ] Reports in correct format

---

## C. System Testing

### Stability
- [ ] **No crashes**
  - [ ] App doesn't crash on startup
  - [ ] App doesn't crash during navigation
  - [ ] App doesn't crash during data load
  - [ ] App doesn't crash on error

- [ ] **Error messages in Arabic**
  - [ ] All error messages in Arabic
  - [ ] Error messages clear and helpful
  - [ ] Error messages actionable

### Responsiveness
- [ ] **Responsive on all devices**
  - [ ] Web (1920x1080) - Desktop
  - [ ] Web (1366x768) - Laptop
  - [ ] Mobile (375x667) - iPhone SE
  - [ ] Mobile (414x896) - iPhone XR
  - [ ] Tablet (768x1024) - iPad
  - [ ] Tablet (1024x768) - iPad Landscape

### Performance
- [ ] **Fast loading (< 2 seconds)**
  - [ ] App loads in < 2 seconds
  - [ ] Screens load in < 1 second
  - [ ] Images load in < 1 second
  - [ ] Data loads in < 1 second

### Data Integrity
- [ ] **No data loss**
  - [ ] Data saves correctly
  - [ ] Data persists across sessions
  - [ ] Data syncs correctly
  - [ ] No duplicate data

### Real-time Updates
- [ ] **Real-time updates working**
  - [ ] Student updates reflect in admin
  - [ ] Admin updates reflect in student
  - [ ] Chat messages update in real-time
  - [ ] Notifications received immediately

### Notifications
- [ ] **Notifications working**
  - [ ] Push notifications received
  - [ ] In-app notifications received
  - [ ] Notification badge updates
  - [ ] Notification tap navigates correctly

### Offline Mode
- [ ] **Offline mode working**
  - [ ] App works offline
  - [ ] Cached data accessible
  - [ ] Offline indicator shown
  - [ ] Data syncs when online

---

## D. Edge Cases Testing

### Invalid Input
- [ ] **Invalid email**
  - [ ] Shows error message
  - [ ] Prevents submission
  - [ ] Message in Arabic

- [ ] **Wrong OTP code**
  - [ ] Shows error message
  - [ ] Allows retry
  - [ ] Blocks after 3 attempts

- [ ] **Expired code**
  - [ ] Shows error message
  - [ ] Prompts to request new code
  - [ ] Message in Arabic

### Network Issues
- [ ] **Network disconnection**
  - [ ] Shows offline indicator
  - [ ] App continues to work
  - [ ] Data saves locally
  - [ ] Syncs when reconnected

- [ ] **Slow network**
  - [ ] Shows loading indicator
  - [ ] Doesn't timeout
  - [ ] Handles gracefully

### Concurrent Operations
- [ ] **Concurrent requests**
  - [ ] Handles multiple requests
  - [ ] No race conditions
  - [ ] Data consistency maintained

### Large Data
- [ ] **Large file upload**
  - [ ] Handles large files (up to 10MB)
  - [ ] Shows progress
  - [ ] Doesn't timeout
  - [ ] Uploads successfully

### Session Management
- [ ] **Session timeout**
  - [ ] Session expires after timeout
  - [ ] Redirects to login
  - [ ] Shows timeout message
  - [ ] Message in Arabic

---

## E. Accessibility Testing

### Visual Accessibility
- [ ] **Text readable**
  - [ ] Font size adequate
  - [ ] Contrast sufficient
  - [ ] Text clear on all backgrounds

### Screen Reader
- [ ] **Screen reader compatible**
  - [ ] All elements labeled
  - [ ] Navigation logical
  - [ ] Announcements clear

### Keyboard Navigation
- [ ] **Keyboard navigation works**
  - [ ] Tab order logical
  - [ ] All elements accessible
  - [ ] Focus indicators visible

---

## F. Security Testing

### Authentication
- [ ] **Authentication secure**
  - [ ] Passwords encrypted
  - [ ] Sessions secure
  - [ ] Tokens valid
  - [ ] Logout clears session

### Authorization
- [ ] **Authorization correct**
  - [ ] Students can't access admin features
  - [ ] Admins can access all features
  - [ ] Role-based access working

### Data Protection
- [ ] **Data protected**
  - [ ] Sensitive data encrypted
  - [ ] Data not exposed in logs
  - [ ] API calls secure

---

## G. Browser Compatibility

### Web Browsers
- [ ] **Chrome** - Latest version
- [ ] **Firefox** - Latest version
- [ ] **Safari** - Latest version
- [ ] **Edge** - Latest version

### Mobile Browsers
- [ ] **Chrome Mobile** - Android
- [ ] **Safari Mobile** - iOS

---

## H. Mobile Compatibility

### Android
- [ ] **Android 10+** - Tested
- [ ] **Android 11** - Tested
- [ ] **Android 12** - Tested
- [ ] **Android 13** - Tested
- [ ] **Android 14** - Tested

### iOS
- [ ] **iOS 14** - Tested
- [ ] **iOS 15** - Tested
- [ ] **iOS 16** - Tested
- [ ] **iOS 17** - Tested

---

## I. Bug Report Template

### Bug ID: [AUTO-GENERATED]
**Title:** [Brief description]
**Severity:** [Critical / High / Medium / Low]
**Priority:** [P1 / P2 / P3 / P4]
**Status:** [Open / In Progress / Resolved / Closed]

**Description:**
[Detailed description of the bug]

**Steps to Reproduce:**
1. [Step 1]
2. [Step 2]
3. [Step 3]

**Expected Behavior:**
[What should happen]

**Actual Behavior:**
[What actually happens]

**Environment:**
- Device: [Device model]
- OS: [OS version]
- App Version: [Version]
- Browser: [Browser version] (if web)

**Screenshots/Videos:**
[Attach screenshots or videos]

**Additional Information:**
[Any other relevant information]

---

## J. Test Result Summary

### Overall Status
- **Total Test Cases:** [COUNT]
- **Passed:** [COUNT]
- **Failed:** [COUNT]
- **Blocked:** [COUNT]
- **Not Tested:** [COUNT]
- **Pass Rate:** [PERCENTAGE]%

### By Category
- **Student User:** [PASSED/FAILED]
- **Admin User:** [PASSED/FAILED]
- **System:** [PASSED/FAILED]
- **Edge Cases:** [PASSED/FAILED]
- **Accessibility:** [PASSED/FAILED]
- **Security:** [PASSED/FAILED]
- **Browser Compatibility:** [PASSED/FAILED]
- **Mobile Compatibility:** [PASSED/FAILED]

### Critical Issues Found
1. [Issue 1]
2. [Issue 2]
3. [Issue 3]

### Recommendations
1. [Recommendation 1]
2. [Recommendation 2]
3. [Recommendation 3]

---

## K. Sign-off

### Tester Sign-off
**Tester Name:** _______________________
**Date:** _______________________
**Signature:** _______________________

### Product Owner Sign-off
**Product Owner:** _______________________
**Date:** _______________________
**Signature:** _______________________

### QA Lead Sign-off
**QA Lead:** _______________________
**Date:** _______________________
**Signature:** _______________________

### Final Approval
**Approved for Production:** ☐ Yes ☐ No
**Date:** _______________________
**Approved By:** _______________________

---

## L. Notes

[Additional notes, observations, or comments]

---

**Document Version:** 1.0
**Last Updated:** May 31, 2026
