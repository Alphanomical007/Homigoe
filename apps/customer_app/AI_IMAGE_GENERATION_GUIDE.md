# AI Image Generation Guide for Subcategories

This guide helps you create stunning AI-generated images for your subcategories in the Visual Subcategory Experience.

## 🎨 Image Specifications

### Technical Requirements
- **Format**: JPG or WebP (for smaller file size)
- **Dimensions**: 512x512px (minimum) or 1024x1024px (recommended)
- **Aspect Ratio**: 1:1 (square)
- **File Size**: Under 200KB (optimized)
- **Color Space**: sRGB

### Design Requirements
- **Style**: Modern, clean, stylized illustrations (not photorealistic)
- **Background**: Gradient or blurred (ensures text overlay is readable)
- **Subject**: Centrally positioned, clear representation of subcategory
- **Colors**: Vibrant but professional (matches Homigo brand)
- **Details**: Simple enough to be recognizable at small sizes

## 🤖 AI Generation Prompts

### Home Services

#### Plumbing
```
A modern chrome faucet with water droplets, clean teal gradient background, 
professional aesthetic, minimalist design, bright lighting, studio quality
```

#### Electrical Work
```
Elegant glowing light bulb with circuit board patterns, warm amber gradient, 
modern tech aesthetic, soft glow effect, minimalist composition
```

#### Carpentry
```
Stylized wooden planks and tools arrangement, natural wood grain texture, 
warm brown gradient background, professional craftsmanship vibe, clean design
```

#### Painting
```
Paint rollers and brush with color swatches, rainbow gradient background, 
artistic yet professional, clean modern aesthetic, vibrant colors
```

#### AC Repair
```
Modern air conditioner unit with cool air flow visualization, 
icy blue gradient background, fresh and clean aesthetic, professional quality
```

### Beauty Services

#### Haircuts
```
Professional hair scissors and comb on gradient background, 
sleek silver metallic, purple-pink gradient, salon aesthetic, 
modern minimalist design, beauty industry vibe
```

#### Hair Coloring
```
Vibrant hair color swatches flowing, rainbow gradient, 
beauty salon aesthetic, professional quality, artistic composition
```

#### Facial Treatments
```
Spa stones and lotus flower, serene zen background with soft green gradient, 
wellness aesthetic, calming composition, luxury spa vibe
```

#### Makeup Services
```
Professional makeup brushes arranged artistically, rose gold gradient, 
beauty industry aesthetic, elegant composition, luxury feel
```

#### Manicure & Pedicure
```
Polished nails with nail polish bottles, pastel gradient background, 
beauty salon aesthetic, clean professional look, feminine elegance
```

### Cleaning Services

#### Deep Cleaning
```
Sparkling clean surfaces with shine effects, bright white and blue gradient, 
fresh and spotless aesthetic, professional cleaning vibe
```

#### Kitchen Cleaning
```
Spotless modern kitchen counter, bright and clean aesthetic, 
white gradient background, professional quality, hygiene focus
```

#### Bathroom Cleaning
```
Sparkling clean bathroom fixtures, fresh blue gradient, 
hygiene and cleanliness aesthetic, professional quality
```

#### Window Cleaning
```
Crystal clear window with sun rays through, sky blue gradient, 
spotless aesthetic, professional window cleaning vibe
```

### Pest Control

#### Termite Control
```
Protective shield against pests, green safety gradient background, 
professional pest control aesthetic, reassuring and safe vibe
```

#### Mosquito Control
```
Mosquito repellent shield visualization, tropical green gradient, 
safe home aesthetic, professional pest management
```

#### Rodent Control
```
Home protection shield concept, safe home aesthetic, 
warm orange gradient, professional quality
```

## 🛠️ Recommended AI Tools

### 1. **Midjourney** (Best Quality)
- **Pros**: Highest quality, artistic control, consistent style
- **Cons**: Requires Discord, paid subscription
- **Prompt Format**: `/imagine {your prompt} --ar 1:1 --style raw --q 2`

### 2. **DALL-E 3** (via ChatGPT Plus)
- **Pros**: Easy to use, great for specific requests, good quality
- **Cons**: Paid subscription, less artistic control
- **Usage**: Paste prompts directly into ChatGPT

### 3. **Stable Diffusion** (Free & Local)
- **Pros**: Free, run locally, full control
- **Cons**: Steeper learning curve, needs good GPU
- **Tools**: Automatic1111, ComfyUI

### 4. **Adobe Firefly** (Commercial Safe)
- **Pros**: Commercial license included, high quality
- **Cons**: Paid, less control over style
- **Usage**: Use prompts in Firefly interface

## 📸 Post-Processing Steps

### 1. **Optimization** (Required)
```bash
# Using ImageMagick
magick input.png -resize 512x512 -quality 85 output.jpg

# Using online tool
https://tinypng.com/ (drag and drop, download optimized)
```

### 2. **Add Subtle Gradient Overlay** (Optional)
For better text legibility, add a subtle gradient scrim at the bottom:
```bash
# Using ImageMagick
magick input.jpg \
  \( -size 512x512 gradient:transparent-black -alpha set \) \
  -gravity South -compose Over -composite \
  output.jpg
```

### 3. **Batch Processing** (For multiple images)
```bash
# Resize and optimize all PNG files
for file in *.png; do
  magick "$file" -resize 512x512 -quality 85 "${file%.png}.jpg"
done
```

## ☁️ Upload to Firebase Storage

### Option 1: Firebase Console (Manual)
1. Go to Firebase Console → Storage
2. Create folder: `subcategories/`
3. Upload images with naming: `{subcategory-id}.jpg`
   - Example: `plumbing.jpg`, `haircuts.jpg`

### Option 2: Firebase CLI (Automated)
```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login
firebase login

# Upload all images
firebase storage:upload subcategories/*.jpg gs://your-bucket/subcategories/
```

### Option 3: Script (Batch Upload)
```javascript
// upload-subcategory-images.js
const admin = require('firebase-admin');
const fs = require('fs');
const path = require('path');

admin.initializeApp();
const bucket = admin.storage().bucket();

const imagesDir = './subcategory-images';

async function uploadImages() {
  const files = fs.readdirSync(imagesDir);
  
  for (const file of files) {
    const filePath = path.join(imagesDir, file);
    const destination = `subcategories/${file}`;
    
    await bucket.upload(filePath, {
      destination,
      metadata: {
        cacheControl: 'public, max-age=31536000', // 1 year cache
      },
    });
    
    console.log(`✅ Uploaded: ${file}`);
  }
}

uploadImages();
```

## 🔗 Update Firestore with Image URLs

### Manual Update (Firebase Console)
1. Go to Firestore → `mainCategories` → `{categoryId}` → `subCategories`
2. For each subcategory, add field:
   - **Field**: `imageUrl`
   - **Value**: `https://firebasestorage.googleapis.com/v0/b/your-bucket/o/subcategories%2F{subcategory-id}.jpg?alt=media`

### Automated Update (Script)
```javascript
// update-firestore-images.js
const admin = require('firebase-admin');
admin.initializeApp();

const db = admin.firestore();

const imageMapping = {
  'plumbing': 'plumbing.jpg',
  'electrical': 'electrical.jpg',
  'carpentry': 'carpentry.jpg',
  // ... add all mappings
};

async function updateImageUrls() {
  const categoriesRef = db.collection('mainCategories');
  const snapshot = await categoriesRef.get();
  
  for (const doc of snapshot.docs) {
    const categoryData = doc.data();
    const subCategories = categoryData.subCategories || {};
    
    for (const [subId, subData] of Object.entries(subCategories)) {
      if (imageMapping[subId]) {
        const imageUrl = `https://firebasestorage.googleapis.com/v0/b/your-bucket/o/subcategories%2F${imageMapping[subId]}?alt=media`;
        
        await doc.ref.update({
          [`subCategories.${subId}.imageUrl`]: imageUrl,
        });
        
        console.log(`✅ Updated ${subId}: ${imageUrl}`);
      }
    }
  }
}

updateImageUrls();
```

## ✅ Quality Checklist

Before deploying images to production:

- [ ] All images are exactly 512x512px or 1024x1024px
- [ ] File size is under 200KB each
- [ ] Images use JPG or WebP format
- [ ] Background has gradient or blur (text will be readable)
- [ ] Subject is clearly visible and centered
- [ ] Colors match Homigo brand aesthetic
- [ ] Images look good at small sizes (test at 120x76)
- [ ] All subcategories have unique images (no duplicates)
- [ ] Images are uploaded to Firebase Storage
- [ ] Firestore `imageUrl` fields are updated
- [ ] Cache-Control headers are set for CDN efficiency
- [ ] Test on slow network (images load gracefully)

## 📊 Analytics & Monitoring

Track image performance:

```dart
// Log when images fail to load
FirebaseAnalytics.instance.logEvent(
  name: 'subcategory_image_error',
  parameters: {
    'subcategory_id': subcategory.id,
    'image_url': subcategory.imageUrl,
  },
);

// Monitor image load times
final stopwatch = Stopwatch()..start();
Image.network(
  subcategory.imageUrl,
  frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
    if (frame != null) {
      stopwatch.stop();
      FirebaseAnalytics.instance.logEvent(
        name: 'subcategory_image_loaded',
        parameters: {
          'subcategory_id': subcategory.id,
          'load_time_ms': stopwatch.elapsedMilliseconds,
        },
      );
    }
    return child;
  },
);
```

## 🎯 A/B Testing Images

Test different image styles to see what converts better:

```dart
// Remote Config setup
final imageStyle = FirebaseRemoteConfig.instance.getString('subcategory_image_style');

final imageUrl = imageStyle == 'photorealistic'
    ? 'gs://bucket/subcategories/photorealistic/${subcategory.id}.jpg'
    : 'gs://bucket/subcategories/illustrated/${subcategory.id}.jpg';
```

## 🚀 Performance Tips

1. **Use WebP format** for 25-35% smaller file sizes
2. **Enable CDN caching** with proper Cache-Control headers
3. **Lazy load images** below the fold
4. **Preload hero images** for faster perceived performance
5. **Use progressive JPEGs** for better loading experience

---

**Need Help?** Contact the Homigo design team or check internal Figma files for brand guidelines.

**Last Updated**: 2025-10-27
