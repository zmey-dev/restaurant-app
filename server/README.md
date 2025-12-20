# Restaurant App - Password Reset Server

Node.js server with Firebase Admin SDK for password reset functionality.

## Setup

### 1. Download Firebase Service Account Key

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: `restaurant-c4023`
3. Click ⚙️ (Settings) → Project settings
4. Go to "Service accounts" tab
5. Click "Generate new private key"
6. Save the downloaded file as `serviceAccountKey.json` in this directory

### 2. Local Testing

```bash
# Install dependencies (already done)
npm install

# Start server
npm start
```

Server will run on http://localhost:3000

### 3. Deploy to Render (Free Hosting)

1. Create account at https://render.com (no credit card required)
2. Click "New +" → "Web Service"
3. Connect your GitHub repository (or use this directory)
4. Configure:
   - **Name**: restaurant-password-reset
   - **Environment**: Node
   - **Build Command**: `npm install`
   - **Start Command**: `npm start`
5. Add Environment Variable:
   - **Key**: `FIREBASE_SERVICE_ACCOUNT`
   - **Value**: Paste entire content of `serviceAccountKey.json` (minified, one line)
6. Click "Create Web Service"

Your server will be deployed at: `https://restaurant-password-reset.onrender.com`

## API Endpoints

### Health Check
```
GET /
```

Response:
```json
{
  "status": "ok",
  "message": "Restaurant App Password Reset Server",
  "timestamp": "2024-01-01T00:00:00.000Z"
}
```

### Reset Password
```
POST /reset-password
Content-Type: application/json
```

Request Body:
```json
{
  "email": "user@example.com",
  "newPassword": "newpassword123"
}
```

Response (Success):
```json
{
  "success": true,
  "message": "Contraseña restablecida correctamente."
}
```

Response (Error):
```json
{
  "success": false,
  "message": "Error message here"
}
```

## Security

- Service account key is NEVER committed to git
- Server validates verified password reset requests in Firestore
- Password reset codes expire after 30 minutes
- Each reset code can only be used once

## Cost

- **Free** on Render free tier
- No credit card required
- Server sleeps after 15 minutes of inactivity (wakes up automatically on request)
