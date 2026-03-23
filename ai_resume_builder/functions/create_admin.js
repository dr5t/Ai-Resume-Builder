const admin = require('firebase-admin');
admin.initializeApp({ projectId: 'ai-resume-builder-2026' });

async function createSuperAdmin() {
  const email = 'superadmin@airesume.com';
  const password = 'SuperAdmin2026!';
  
  try {
    // 1. Create the user in Firebase Auth
    const userRecord = await admin.auth().createUser({
      email: email,
      password: password,
    });

    console.log('Successfully created new user:', userRecord.uid);

    // 2. Insert the user into Firestore with the 'superAdmin' role
    await admin.firestore().collection('users').doc(userRecord.uid).set({
      email: email,
      role: 'superAdmin',
      createdAt: admin.firestore.FieldValue.serverTimestamp()
    });

    console.log('Successfully applied superAdmin role in Firestore!');
    console.log('\n--- SUPER ADMIN CREDENTIALS ---');
    console.log('Email:', email);
    console.log('Password:', password);
    process.exit(0);

  } catch (error) {
    // If user already exists, let's just update their role
    if (error.code === 'auth/email-already-exists') {
      const user = await admin.auth().getUserByEmail(email);
      await admin.firestore().collection('users').doc(user.uid).set({
        email: email,
        role: 'superAdmin',
        createdAt: admin.firestore.FieldValue.serverTimestamp()
      });
      console.log('User already existed. Successfully applied superAdmin role in Firestore to existing user!');
      console.log('\n--- SUPER ADMIN CREDENTIALS ---');
      console.log('Email:', email);
      console.log('Password:', password);
      process.exit(0);
    } else {
      console.error('Error creating new user:', error);
      process.exit(1);
    }
  }
}

createSuperAdmin();
