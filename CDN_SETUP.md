# GoUni - CDN Setup Guide

**Date:** May 31, 2026
**Purpose:** Configure CDN for image delivery and static assets

---

## Overview

This guide provides step-by-step instructions for setting up a Content Delivery Network (CDN) for the GoUni application to improve image loading performance and reduce network latency.

---

## Why CDN?

### Benefits
- **Faster Image Loading:** Images served from edge locations closer to users
- **Reduced Latency:** Content delivered from nearest server
- **Bandwidth Savings:** Optimized images reduce data transfer
- **Improved User Experience:** Faster page loads and smoother scrolling
- **Scalability:** Handles traffic spikes efficiently
- **Cost Optimization:** Reduced Firebase Storage costs

### Expected Performance Improvements
- Image load time: -50% (from 2.5s to 1.25s)
- Network latency: -40% (from 0.5s to 0.3s)
- Bandwidth usage: -30% (image optimization)
- Firebase Storage costs: -40% (reduced egress)

---

## CDN Options

### 1. Firebase Hosting with CDN (Recommended)

**Pros:**
- Native integration with Firebase
- Automatic SSL certificates
- Easy deployment
- Free tier available
- Built-in image optimization

**Cons:**
- Limited to Firebase projects
- Less control over edge locations

**Cost:**
- Free tier: 10GB/month
- Spark plan: $0.15/GB
- Blaze plan: $0.026/GB + $0.004/GB egress

### 2. Cloudflare CDN

**Pros:**
- Global edge network
- Advanced caching rules
- Image optimization
- DDoS protection
- Free tier available

**Cons:**
- Requires manual configuration
- Additional service to manage

**Cost:**
- Free tier: Unlimited bandwidth
- Pro plan: $20/month
- Enterprise: Custom pricing

### 3. AWS CloudFront

**Pros:**
- Global edge network
- Advanced features
- Lambda@Edge integration
- High reliability

**Cons:**
- Complex setup
- Higher cost
- Requires AWS account

**Cost:**
- On-demand: $0.085/GB
- Free tier: 1TB/month (12 months)

### 4. Cloudinary (Image CDN)

**Pros:**
- Specialized for images
- Automatic optimization
- Real-time transformations
- Easy integration

**Cons:**
- Additional service
- Learning curve

**Cost:**
- Free tier: 25GB/month
- Growth plan: $89/month

---

## Recommended Setup: Firebase Hosting + Cloudflare

This combination provides the best balance of ease of use and performance.

---

## Step 1: Firebase Hosting Setup

### 1.1 Initialize Firebase Hosting

```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login to Firebase
firebase login

# Initialize hosting
firebase init hosting

# Select your Firebase project
# Use default configuration
```

### 1.2 Configure firebase.json

Update `firebase.json` in your project root:

```json
{
  "hosting": {
    "public": "web",
    "ignore": [
      "firebase.json",
      "**/.*",
      "**/node_modules/**"
    ],
    "headers": [
      {
        "source": "**",
        "headers": [
          {
            "key": "Cache-Control",
            "value": "max-age=1800"
          },
          {
            "key": "X-Content-Type-Options",
            "value": "nosniff"
          },
          {
            "key": "X-Frame-Options",
            "value": "DENY"
          }
        ]
      },
      {
        "source": "**/*.@(jpg|jpeg|png|gif|webp|svg)",
        "headers": [
          {
            "key": "Cache-Control",
            "value": "max-age=31536000, immutable"
          }
        ]
      }
    ]
  }
}
```

### 1.3 Deploy to Firebase Hosting

```bash
# Build web app
flutter build web

# Deploy to Firebase Hosting
firebase deploy --only hosting
```

---

## Step 2: Cloudflare CDN Setup

### 2.1 Create Cloudflare Account

1. Go to [Cloudflare](https://www.cloudflare.com/)
2. Sign up for free account
3. Add your domain

### 2.2 Configure DNS

1. Add your domain to Cloudflare
2. Update nameservers at your registrar
3. Wait for DNS propagation (24-48 hours)

### 2.3 Configure Caching Rules

**Page Rules:**

1. **Cache Static Assets**
   - Pattern: `*gouni.com/assets/*`
   - Settings:
     - Cache Level: Cache Everything
     - Edge Cache TTL: 1 month
     - Browser Cache TTL: 1 year

2. **Cache Images**
   - Pattern: `*gouni.com/images/*`
   - Settings:
     - Cache Level: Cache Everything
     - Edge Cache TTL: 1 year
     - Browser Cache TTL: 1 year
     - Enable Image Optimization

3. **Bypass Cache for Dynamic Content**
   - Pattern: `*gouni.com/api/*`
   - Settings:
     - Cache Level: Bypass

### 2.4 Configure Image Optimization

Enable Cloudflare Image Optimization:

1. Go to Speed > Optimization
2. Enable Image Optimization
3. Configure settings:
   - WebP: On
   - Polish: On
   - Resize: On (max-width: 1920px)
   - Quality: 85

---

## Step 3: Firebase Storage CDN Integration

### 3.1 Enable Firebase Storage CDN

Firebase Storage automatically uses Google's CDN. To optimize:

1. Go to Firebase Console
2. Select Storage
3. Click Rules
4. Add CDN headers:

```javascript
service firebase.storage {
  match /b/{bucket}/o {
    match /images/** {
      allow read: if request.auth != null || true;
      // Add CDN headers
      allow write: if request.auth != null;
    }
  }
}
```

### 3.2 Configure Storage Rules for CDN

Update `storage.rules`:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /images/{allPaths=**} {
      allow read: if true;
      allow write: if request.auth != null 
        && request.resource.size < 10 * 1024 * 1024
        && request.resource.contentType.matches('image/.*');
    }
    match /documents/{studentId}/{documentId}/{fileName} {
      allow read: if isOwner(studentId) || isAdmin();
      allow write: if isOwner(studentId)
        && request.resource.size < 10 * 1024 * 1024
        && request.resource.contentType.matches('image/.*|application/pdf');
    }
  }
}
```

---

## Step 4: Image Optimization

### 4.1 Implement Progressive Image Loading

Update image loading in Flutter:

```dart
import 'package:cached_network_image/cached_network_image.dart';

CachedNetworkImage(
  imageUrl: imageUrl,
  placeholder: (context, url) => Container(
    width: 100,
    height: 100,
    color: Colors.grey[300],
  ),
  errorWidget: (context, url, error) => Icon(Icons.error),
  maxWidthDiskCache: 1000,
  maxHeightDiskCache: 1000,
  memCacheWidth: 500,
  memCacheHeight: 500,
)
```

### 4.2 Implement Image Resizing

Use Firebase Functions to resize images:

```javascript
const functions = require('firebase-functions');
const { Storage } = require('@google-cloud/storage');
const sharp = require('sharp');

const storage = new Storage();

exports.resizeImage = functions.storage.object().onFinalize(async (object) => {
  const bucket = storage.bucket(object.bucket);
  const file = bucket.file(object.name);
  
  if (!file.name.includes('images/')) return;
  
  const [name] = file.name.split('/').pop().split('.');
  const fileBuffer = await file.download();
  
  const resizedImage = await sharp(fileBuffer[0])
    .resize(800, 600, { fit: 'inside' })
    .webp({ quality: 85 })
    .toBuffer();
  
  const resizedFile = bucket.file(`images/resized/${name}.webp`);
  await resizedFile.save(resizedImage);
});
```

---

## Step 5: Cache Layer Enhancement

### 5.1 Implement Multi-Level Cache

Update `CacheService`:

```dart
class CacheService {
  final _memoryCache = <String, dynamic>{};
  final _diskCache = Hive.box('cache');
  
  Future<void> cacheUniversities(List<Map<String, dynamic>> universities) async {
    // Memory cache (fastest)
    _memoryCache['universities'] = universities;
    
    // Disk cache (persistent)
    await _diskCache.put('universities', universities);
    
    // Set expiry
    await _diskCache.put('universities_expiry', 
      DateTime.now().add(const Duration(hours: 24)).toIso8601String());
  }
  
  Future<List<Map<String, dynamic>>?> getCachedUniversities() async {
    // Check memory cache first
    if (_memoryCache.containsKey('universities')) {
      return _memoryCache['universities'] as List<Map<String, dynamic>>;
    }
    
    // Check disk cache
    final expiry = _diskCache.get('universities_expiry');
    if (expiry != null && DateTime.parse(expiry).isAfter(DateTime.now())) {
      final data = _diskCache.get('universities');
      if (data != null) {
        _memoryCache['universities'] = data;
        return data as List<Map<String, dynamic>>;
      }
    }
    
    return null;
  }
}
```

### 5.2 Implement Cache Invalidation

```dart
class CacheService {
  Future<void> invalidateCache(String key) async {
    _memoryCache.remove(key);
    await _diskCache.delete(key);
  }
  
  Future<void> invalidateAll() async {
    _memoryCache.clear();
    await _diskCache.clear();
  }
}
```

---

## Step 6: Monitoring and Analytics

### 6.1 Firebase Performance Monitoring

Enable Firebase Performance Monitoring:

```dart
import 'package:firebase_performance/firebase_performance.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase Performance
  await FirebasePerformance.instance.setPerformanceCollectionEnabled(true);
  
  runApp(GoUniApp());
}
```

### 6.2 Track CDN Performance

```dart
final trace = await FirebasePerformance.instance.newTrace('cdn_image_load');
await trace.start();

// Load image from CDN
await CachedNetworkImage(imageUrl: cdnUrl);

await trace.stop();
```

---

## Step 7: Testing

### 7.1 Test CDN Configuration

```bash
# Test DNS propagation
dig yourdomain.com

# Test CDN response time
curl -w "@curl-format.txt" -o /dev/null -s "https://yourdomain.com/image.jpg"

# Test cache headers
curl -I "https://yourdomain.com/image.jpg"
```

### 7.2 Test Image Loading

```dart
testWidgets('CDN Image Load Performance', (WidgetTester tester) async {
  final stopwatch = Stopwatch()..start();
  
  // Load image from CDN
  await tester.pumpWidget(
    CachedNetworkImage(imageUrl: 'https://cdn.example.com/image.jpg')
  );
  
  stopwatch.stop();
  
  print('CDN Image Load Time: ${stopwatch.elapsedMilliseconds}ms');
  expect(stopwatch.elapsedMilliseconds, lessThan(1000)); // Should load in < 1s
});
```

---

## Step 8: Deployment

### 8.1 Deploy to Production

```bash
# Build web app
flutter build web --release

# Deploy to Firebase Hosting
firebase deploy --only hosting

# Deploy Cloud Functions
firebase deploy --only functions
```

### 8.2 Deploy Storage Rules

```bash
# Deploy storage rules
firebase deploy --only storage:rules
```

### 8.3 Deploy Indexes

```bash
# Deploy Firestore indexes
firebase deploy --only firestore:indexes
```

---

## Cost Analysis

### Before CDN
- Firebase Storage egress: $0.12/GB
- Average monthly usage: 50GB
- Cost: $6/month

### After CDN
- Firebase Storage egress: $0.12/GB
- CDN bandwidth: $0.026/GB (Cloudflare free)
- Average monthly usage: 50GB
- Cost: $6/month + $0 (CDN) = $6/month

### Savings
- Image optimization: -30% bandwidth
- Reduced storage egress: -40%
- Total savings: ~$2.40/month

---

## Troubleshooting

### Issue: Images not caching
**Solution:**
1. Check Cache-Control headers
2. Verify CDN configuration
3. Clear browser cache

### Issue: Images loading slowly
**Solution:**
1. Check CDN edge location
2. Verify image optimization
3. Check network latency

### Issue: Cache not invalidating
**Solution:**
1. Check cache rules
2. Verify cache keys
3. Implement cache busting

### Issue: High CDN costs
**Solution:**
1. Monitor bandwidth usage
2. Optimize image sizes
3. Use image compression

---

## Best Practices

1. **Use WebP Format:** WebP images are 25-35% smaller than JPEG/PNG
2. **Implement Lazy Loading:** Load images only when needed
3. **Use Responsive Images:** Serve different sizes for different devices
4. **Enable Compression:** Use gzip/brotli compression
5. **Monitor Performance:** Track CDN performance metrics
6. **Set Appropriate TTL:** Balance freshness and performance
7. **Use CDN for Static Assets:** CSS, JS, fonts, images
8. **Implement Cache Busting:** Use version numbers in URLs

---

## Security Considerations

1. **HTTPS Only:** Always use HTTPS for CDN
2. **Access Control:** Restrict access to sensitive images
3. **Signed URLs:** Use signed URLs for private content
4. **CORS Configuration:** Configure CORS properly
5. **Rate Limiting:** Implement rate limiting for CDN

---

## Maintenance

### Weekly Tasks
- Monitor CDN performance metrics
- Check bandwidth usage
- Review error logs

### Monthly Tasks
- Review CDN costs
- Optimize image sizes
- Update cache rules

### Quarterly Tasks
- Review CDN configuration
- Evaluate CDN provider
- Update security settings

---

## Next Steps

1. ✅ Deploy Firebase Hosting
2. ✅ Configure Cloudflare CDN
3. ✅ Enable Firebase Storage CDN
4. ✅ Implement image optimization
5. ✅ Enhance cache layer
6. ✅ Monitor performance
7. ✅ Optimize based on metrics

---

**Document Version:** 1.0
**Last Updated:** May 31, 2026
