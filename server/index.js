const express = require('express');
const admin = require('firebase-admin');
const cors = require('cors');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(express.json());

// Initialize Firebase Admin SDK
// For local testing, use service account key file
// For production (Render), use environment variables
let serviceAccount;

if (process.env.FIREBASE_SERVICE_ACCOUNT) {
  // Production: Parse from environment variable
  serviceAccount = JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT);
} else {
  // Local: Load from file
  try {
    serviceAccount = require('./serviceAccountKey.json');
  } catch (error) {
    console.error('⚠️ No service account key found. Set FIREBASE_SERVICE_ACCOUNT env variable or add serviceAccountKey.json');
  }
}

if (serviceAccount) {
  admin.initializeApp({
    credential: admin.credential.cert(serviceAccount)
  });
  console.log('✅ Firebase Admin SDK initialized');
} else {
  console.error('❌ Firebase Admin SDK not initialized - no credentials found');
}

// Health check endpoint
app.get('/', (req, res) => {
  res.json({
    status: 'ok',
    message: 'Restaurant App Password Reset Server',
    timestamp: new Date().toISOString()
  });
});

// Reset password endpoint
app.post('/reset-password', async (req, res) => {
  try {
    const { email, newPassword } = req.body;

    console.log(`🔵 Password reset request for: ${email}`);

    // Validate input
    if (!email || !newPassword) {
      return res.status(400).json({
        success: false,
        message: 'Email and newPassword are required'
      });
    }

    if (newPassword.length < 6) {
      return res.status(400).json({
        success: false,
        message: 'Password must be at least 6 characters long'
      });
    }

    const db = admin.firestore();

    // Check if there's a verified password reset request
    const resetRequestsSnapshot = await db.collection('password_resets')
      .where('email', '==', email.trim())
      .where('verified', '==', true)
      .orderBy('verifiedAt', 'desc')
      .limit(1)
      .get();

    if (resetRequestsSnapshot.empty) {
      console.log('❌ No verified reset request found');
      return res.status(403).json({
        success: false,
        message: 'No se encontró una solicitud de restablecimiento verificada.'
      });
    }

    const resetDoc = resetRequestsSnapshot.docs[0];
    const resetData = resetDoc.data();
    const verifiedAt = resetData.verifiedAt?.toDate();

    // Check if verification is still valid (within 30 minutes)
    if (!verifiedAt || (Date.now() - verifiedAt.getTime()) > 30 * 60 * 1000) {
      console.log('❌ Verification expired');
      return res.status(403).json({
        success: false,
        message: 'La verificación ha expirado. Por favor, inicia el proceso nuevamente.'
      });
    }

    // Check if already used
    if (resetData.used) {
      console.log('❌ Reset request already used');
      return res.status(403).json({
        success: false,
        message: 'Esta solicitud de restablecimiento ya fue utilizada.'
      });
    }

    console.log('🔵 Updating password in Firebase Authentication');

    // Get user by email
    let user;
    try {
      user = await admin.auth().getUserByEmail(email.trim());
    } catch (error) {
      console.log('❌ User not found in Firebase Auth');
      return res.status(404).json({
        success: false,
        message: 'No existe una cuenta con este correo electrónico.'
      });
    }

    // Update the user's password using Firebase Admin SDK
    await admin.auth().updateUser(user.uid, {
      password: newPassword,
    });

    console.log('✅ Password updated successfully in Firebase Auth');

    // Mark the reset request as used
    await resetDoc.ref.update({
      used: true,
      usedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    console.log('✅ Password reset completed successfully');

    res.json({
      success: true,
      message: 'Contraseña restablecida correctamente.',
    });

  } catch (error) {
    console.error('❌ Error resetting password:', error);
    res.status(500).json({
      success: false,
      message: 'Error al restablecer la contraseña: ' + error.message
    });
  }
});

// Start server
app.listen(PORT, () => {
  console.log(`🚀 Server running on port ${PORT}`);
  console.log(`📍 Health check: http://localhost:${PORT}/`);
  console.log(`📍 Reset password: POST http://localhost:${PORT}/reset-password`);
});
