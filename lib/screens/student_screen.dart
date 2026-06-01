import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

class StudentScreen extends StatefulWidget {
  const StudentScreen({super.key});

  @override
  State<StudentScreen> createState() => _StudentScreenState();
}

class _StudentScreenState extends State<StudentScreen> {
  final _firestoreService = FirestoreService();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _rollNumberController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  final _studentIdController = TextEditingController();

  String? _selectedUniversity;
  bool _isLoading = false;

  final List<String> _universities = [
    'جامعة القاهرة',
    'جامعة عين شمس',
    'جامعة الإسكندرية',
    'جامعة الأزهر',
    'جامعة حلوان',
    'جامعة المنيا',
    'جامعة أسيوط',
  ];

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _rollNumberController.dispose();
    _phoneNumberController.dispose();
    _studentIdController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (_firstNameController.text.isEmpty ||
        _lastNameController.text.isEmpty ||
        _rollNumberController.text.isEmpty ||
        _phoneNumberController.text.isEmpty ||
        _studentIdController.text.isEmpty ||
        _selectedUniversity == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('يرجى ملء جميع الحقول')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _firestoreService.saveStudentApplication(
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        rollNumber: _rollNumberController.text,
        phoneNumber: _phoneNumberController.text,
        studentId: _studentIdController.text,
        selectedUniversity: _selectedUniversity!,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حفظ البيانات بنجاح!'),
          backgroundColor: Colors.green,
        ),
      );

      // Clear form
      _firstNameController.clear();
      _lastNameController.clear();
      _rollNumberController.clear();
      _phoneNumberController.clear();
      _studentIdController.clear();
      setState(() => _selectedUniversity = null);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('خطأ: $e')));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('نموذج التسجيل'),
        backgroundColor: Colors.blue.shade700,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // First Name
            TextField(
              controller: _firstNameController,
              decoration: InputDecoration(
                labelText: 'الاسم الأول',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 16),

            // Last Name
            TextField(
              controller: _lastNameController,
              decoration: InputDecoration(
                labelText: 'الاسم الأخير',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 16),

            // Roll Number
            TextField(
              controller: _rollNumberController,
              decoration: InputDecoration(
                labelText: 'رقم الرول',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.numbers),
              ),
            ),
            const SizedBox(height: 16),

            // Phone Number
            TextField(
              controller: _phoneNumberController,
              decoration: InputDecoration(
                labelText: 'رقم الهاتف',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),

            // Student ID
            TextField(
              controller: _studentIdController,
              decoration: InputDecoration(
                labelText: 'رقم الهوية',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.badge),
              ),
            ),
            const SizedBox(height: 16),

            // University Dropdown
            DropdownButtonFormField<String>(
              initialValue: _selectedUniversity,
              decoration: InputDecoration(
                labelText: 'اختر الجامعة',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.school),
              ),
              items: _universities
                  .map(
                    (university) => DropdownMenuItem(
                      value: university,
                      child: Text(university),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() => _selectedUniversity = value);
              },
            ),
            const SizedBox(height: 32),

            // Submit Button
            ElevatedButton(
              onPressed: _isLoading ? null : _submitForm,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'حفظ البيانات',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
