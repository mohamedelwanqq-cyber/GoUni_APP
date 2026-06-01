/**
 * Rate Limiting Service for Cloud Functions
 * 
 * Implements sliding window rate limiting to prevent abuse
 * and protect API endpoints from excessive requests.
 * 
 * Features:
 * - 5 requests per minute per email
 * - Sliding window algorithm
 * - Persistent storage in Firestore
 * - Auto-cleanup of old entries
 * - Custom error messages in Arabic
 */

const admin = require('firebase-admin');
const db = admin.firestore();

const RATE_LIMIT_COLLECTION = 'rate_limits';
const MAX_REQUESTS_PER_MINUTE = 5;
const WINDOW_SIZE_MS = 60 * 1000; // 1 minute
const CLEANUP_THRESHOLD_MS = 2 * 60 * 60 * 1000; // 2 hours

/**
 * Check rate limit for a given email
 * 
 * @param {string} email - User's email address
 * @returns {Promise<Object>} - Rate limit check result
 */
async function checkRateLimit(email) {
  try {
    const now = Date.now();
    const docRef = db.collection(RATE_LIMIT_COLLECTION).doc(email);
    const doc = await docRef.get();

    if (!doc.exists) {
      // First request - create new entry
      await docRef.set({
        email,
        requests: [now],
        createdAt: now,
        updatedAt: now,
      });
      return { allowed: true };
    }

    const data = doc.data();
    const requests = data.requests || [];

    // Remove requests outside the window
    const validRequests = requests.filter(timestamp => now - timestamp < WINDOW_SIZE_MS);

    // Check if limit exceeded
    if (validRequests.length >= MAX_REQUESTS_PER_MINUTE) {
      const oldestRequest = validRequests[0];
      const remainingTime = Math.ceil((oldestRequest + WINDOW_SIZE_MS - now) / 1000);
      
      return {
        allowed: false,
        code: 'rate-limit-exceeded',
        message: `مجاوزت الحد المسموح - انتظر ${remainingTime} ثانية`,
        retryAfter: remainingTime,
      };
    }

    // Add current request
    validRequests.push(now);
    await docRef.update({
      requests: validRequests,
      updatedAt: now,
    });

    return { allowed: true };
  } catch (error) {
    console.error('Rate limit check error:', error);
    // On error, allow request to avoid blocking legitimate traffic
    return { allowed: true };
  }
}

/**
 * Record a request for rate limiting
 * 
 * @param {string} email - User's email address
 * @returns {Promise<void>}
 */
async function recordRequest(email) {
  try {
    const now = Date.now();
    const docRef = db.collection(RATE_LIMIT_COLLECTION).doc(email);
    const doc = await docRef.get();

    if (!doc.exists) {
      await docRef.set({
        email,
        requests: [now],
        createdAt: now,
        updatedAt: now,
      });
    } else {
      const data = doc.data();
      const requests = data.requests || [];
      
      // Remove requests outside the window
      const validRequests = requests.filter(timestamp => now - timestamp < WINDOW_SIZE_MS);
      validRequests.push(now);
      
      await docRef.update({
        requests: validRequests,
        updatedAt: now,
      });
    }
  } catch (error) {
    console.error('Record request error:', error);
  }
}

/**
 * Clean up old rate limit entries
 * 
 * Removes entries older than CLEANUP_THRESHOLD_MS
 * Should be called periodically (e.g., via scheduled function)
 */
async function cleanupOldEntries() {
  try {
    const now = Date.now();
    const cutoffTime = now - CLEANUP_THRESHOLD_MS;
    
    const snapshot = await db
      .collection(RATE_LIMIT_COLLECTION)
      .where('updatedAt', '<', cutoffTime)
      .get();

    const batch = db.batch();
    snapshot.docs.forEach(doc => {
      batch.delete(doc.ref);
    });

    await batch.commit();
    console.log(`Cleaned up ${snapshot.docs.length} old rate limit entries`);
  } catch (error) {
    console.error('Cleanup error:', error);
  }
}

/**
 * Get rate limit status for an email
 * 
 * @param {string} email - User's email address
 * @returns {Promise<Object>} - Rate limit status
 */
async function getRateLimitStatus(email) {
  try {
    const docRef = db.collection(RATE_LIMIT_COLLECTION).doc(email);
    const doc = await docRef.get();

    if (!doc.exists) {
      return {
        email,
        requests: 0,
        remaining: MAX_REQUESTS_PER_MINUTE,
        resetAt: Date.now() + WINDOW_SIZE_MS,
      };
    }

    const data = doc.data();
    const now = Date.now();
    const requests = data.requests || [];
    
    // Remove requests outside the window
    const validRequests = requests.filter(timestamp => now - timestamp < WINDOW_SIZE_MS);
    
    const remaining = MAX_REQUESTS_PER_MINUTE - validRequests.length;
    const oldestRequest = validRequests.length > 0 ? validRequests[0] : now;
    const resetAt = oldestRequest + WINDOW_SIZE_MS;

    return {
      email,
      requests: validRequests.length,
      remaining: Math.max(0, remaining),
      resetAt,
    };
  } catch (error) {
    console.error('Get rate limit status error:', error);
    return {
      email,
      requests: 0,
      remaining: MAX_REQUESTS_PER_MINUTE,
      resetAt: Date.now() + WINDOW_SIZE_MS,
    };
  }
}

/**
 * Reset rate limit for an email (admin function)
 * 
 * @param {string} email - User's email address
 * @returns {Promise<void>}
 */
async function resetRateLimit(email) {
  try {
    await db.collection(RATE_LIMIT_COLLECTION).doc(email).delete();
    console.log(`Rate limit reset for ${email}`);
  } catch (error) {
    console.error('Reset rate limit error:', error);
  }
}

/**
 * Middleware for rate limiting
 * 
 * @param {Object} req - Express request object
 * @param {Object} res - Express response object
 * @param {Function} next - Next middleware function
 */
async function rateLimitMiddleware(req, res, next) {
  const email = req.body.email || req.query.email;

  if (!email) {
    return res.status(400).json({
      success: false,
      code: 'missing-email',
      message: 'البريد الإلكتروني مطلوب',
    });
  }

  const result = await checkRateLimit(email);

  if (!result.allowed) {
    return res.status(429).json({
      success: false,
      code: result.code,
      message: result.message,
      retryAfter: result.retryAfter,
    });
  }

  next();
}

module.exports = {
  checkRateLimit,
  recordRequest,
  cleanupOldEntries,
  getRateLimitStatus,
  resetRateLimit,
  rateLimitMiddleware,
  MAX_REQUESTS_PER_MINUTE,
  WINDOW_SIZE_MS,
};
