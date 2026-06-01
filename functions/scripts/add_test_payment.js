const admin = require('firebase-admin');
const serviceAccount = require('../../service-account-key.json');

// Initialize Firebase Admin
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const db = admin.firestore();

async function addRealPaymentForAllStudents() {
  try {
    // Get all students
    const usersSnapshot = await db.collection('users').get();
    const students = usersSnapshot.docs.filter(doc => doc.data().role === 'student');
    
    console.log(`Found ${students.length} students`);
    
    for (const studentDoc of students) {
      const studentId = studentDoc.id;
      const studentName = studentDoc.data().name || 'Student';
      
      // Check if payment already exists
      const existingPayment = await db.collection('payments')
        .where('studentId', '==', studentId)
        .where('type', '==', 'application_service')
        .where('status', '==', 'required')
        .get();
      
      if (!existingPayment.empty) {
        console.log(`⏭️  Student ${studentName} (${studentId}) already has a payment`);
        continue;
      }
      
      // Create a real payment for application service
      const paymentRef = await db.collection('payments').add({
        studentId: studentId,
        label: 'رسوم خدمة التقديم',
        labelAr: 'رسوم خدمة التقديم',
        labelEn: 'Application service fee',
        amount: 500,
        status: 'required',
        type: 'application_service',
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });
      
      console.log(`✅ Payment added for ${studentName} (${studentId}): ${paymentRef.id}`);
    }
    
    console.log('\n✅ All payments added successfully');
  } catch (error) {
    console.error('❌ Error adding payments:', error);
  }
}

addRealPaymentForAllStudents().then(() => process.exit(0));
