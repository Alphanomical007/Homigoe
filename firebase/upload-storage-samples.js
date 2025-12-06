#!/usr/bin/env node

/**
 * Firebase Storage Sample Data Upload Script
 * 
 * This script uploads sample images and files to Firebase Storage emulator
 * to populate all storage buckets with test data.
 */

const admin = require('firebase-admin');
const fs = require('fs');
const path = require('path');
const https = require('https');
const http = require('http');

// Initialize Firebase Admin for emulator
process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8080';
process.env.FIREBASE_STORAGE_EMULATOR_HOST = 'localhost:9199';

admin.initializeApp({
    projectId: 'homigoe-admin',
    storageBucket: 'homigoe-admin.appspot.com'
});

const bucket = admin.storage().bucket();

console.log('✓ Connected to Storage Emulator at localhost:9199\n');

/**
 * Download image from URL
 */
async function downloadImage(url) {
    return new Promise((resolve, reject) => {
        const protocol = url.startsWith('https') ? https : http;
        protocol.get(url, (response) => {
            if (response.statusCode !== 200) {
                reject(new Error(`Failed to download: ${response.statusCode}`));
                return;
            }

            const chunks = [];
            response.on('data', (chunk) => chunks.push(chunk));
            response.on('end', () => resolve(Buffer.concat(chunks)));
            response.on('error', reject);
        }).on('error', reject);
    });
}

/**
 * Create a sample text file
 */
function createTextFile(content) {
    return Buffer.from(content, 'utf-8');
}

/**
 * Create a sample PDF content
 */
function createPDFFile(title, content) {
    // Simple PDF header and content
    const pdfContent = `%PDF-1.4
1 0 obj
<<
/Type /Catalog
/Pages 2 0 R
>>
endobj
2 0 obj
<<
/Type /Pages
/Kids [3 0 R]
/Count 1
>>
endobj
3 0 obj
<<
/Type /Page
/Parent 2 0 R
/Resources <<
/Font <<
/F1 <<
/Type /Font
/Subtype /Type1
/BaseFont /Helvetica
>>
>>
>>
/MediaBox [0 0 612 792]
/Contents 4 0 R
>>
endobj
4 0 obj
<<
/Length 44
>>
stream
BT
/F1 12 Tf
50 750 Td
(${title}) Tj
ET
endstream
endobj
xref
0 5
0000000000 65535 f 
0000000009 00000 n 
0000000058 00000 n 
0000000115 00000 n 
0000000317 00000 n 
trailer
<<
/Size 5
/Root 1 0 R
>>
startxref
410
%%EOF`;
    return Buffer.from(pdfContent, 'utf-8');
}

/**
 * Upload file to storage
 */
async function uploadFile(filePath, buffer, metadata = {}) {
    const file = bucket.file(filePath);

    await file.save(buffer, {
        metadata: {
            contentType: metadata.contentType || 'application/octet-stream',
            metadata: metadata.customMetadata || {}
        }
    });

    console.log(`  ✓ Uploaded: ${filePath}`);
}

/**
 * Upload all sample storage data
 */
async function uploadAllSampleData() {
    console.log('🚀 Starting storage sample data upload...\n');
    console.log('============================================================\n');

    try {
        // 1. Customer Profile Pictures
        console.log('📸 Uploading customer profile pictures...');
        const customerAvatars = [
            { userId: 'user_001', url: 'https://i.pravatar.cc/300?img=12' },
            { userId: 'user_003', url: 'https://i.pravatar.cc/300?img=45' },
            { userId: 'user_005', url: 'https://i.pravatar.cc/300?img=33' },
        ];

        for (const avatar of customerAvatars) {
            try {
                const buffer = await downloadImage(avatar.url);
                await uploadFile(
                    `profiles/customers/${avatar.userId}/avatar.jpg`,
                    buffer, { contentType: 'image/jpeg' }
                );
            } catch (err) {
                console.log(`  ⚠ Skipped ${avatar.userId} (download failed)`);
            }
        }

        // 2. Provider Logos
        console.log('\n🏢 Uploading provider logos...');
        const providerLogos = [
            { providerId: 'provider_profile_001', url: 'https://i.pravatar.cc/300?img=60' },
            { providerId: 'provider_profile_002', url: 'https://i.pravatar.cc/300?img=61' },
            { providerId: 'provider_profile_003', url: 'https://i.pravatar.cc/300?img=62' },
        ];

        for (const logo of providerLogos) {
            try {
                const buffer = await downloadImage(logo.url);
                await uploadFile(
                    `profiles/providers/${logo.providerId}/logo.jpg`,
                    buffer, { contentType: 'image/jpeg' }
                );
            } catch (err) {
                console.log(`  ⚠ Skipped ${logo.providerId} (download failed)`);
            }
        }

        // 3. Service Images
        console.log('\n🛠️ Uploading service images...');
        const serviceImages = [
            { serviceId: 'service_001', main: 'https://picsum.photos/800/600?random=1', gallery: 3 },
            { serviceId: 'service_002', main: 'https://picsum.photos/800/600?random=2', gallery: 2 },
            { serviceId: 'service_003', main: 'https://picsum.photos/800/600?random=3', gallery: 2 },
            { serviceId: 'service_004', main: 'https://picsum.photos/800/600?random=4', gallery: 1 },
            { serviceId: 'service_005', main: 'https://picsum.photos/800/600?random=5', gallery: 1 },
        ];

        for (const service of serviceImages) {
            try {
                // Upload main image
                const mainBuffer = await downloadImage(service.main);
                await uploadFile(
                    `services/${service.serviceId}/main.jpg`,
                    mainBuffer, { contentType: 'image/jpeg' }
                );

                // Upload gallery images
                for (let i = 1; i <= service.gallery; i++) {
                    const galleryBuffer = await downloadImage(`https://picsum.photos/800/600?random=${service.serviceId}_${i}`);
                    await uploadFile(
                        `services/${service.serviceId}/gallery/image${i}.jpg`,
                        galleryBuffer, { contentType: 'image/jpeg' }
                    );
                }
            } catch (err) {
                console.log(`  ⚠ Skipped ${service.serviceId} (download failed)`);
            }
        }

        // 4. Provider Portfolio Images
        console.log('\n🎨 Uploading provider portfolio images...');
        const portfolios = [
            { providerId: 'provider_profile_001', count: 4 },
            { providerId: 'provider_profile_002', count: 3 },
            { providerId: 'provider_profile_003', count: 3 },
        ];

        for (const portfolio of portfolios) {
            for (let i = 1; i <= portfolio.count; i++) {
                try {
                    const buffer = await downloadImage(`https://picsum.photos/800/600?random=portfolio_${portfolio.providerId}_${i}`);
                    await uploadFile(
                        `providers/${portfolio.providerId}/portfolio/photo${i}.jpg`,
                        buffer, { contentType: 'image/jpeg' }
                    );
                } catch (err) {
                    console.log(`  ⚠ Skipped portfolio image (download failed)`);
                }
            }
        }

        // 5. Provider Documents
        console.log('\n📄 Uploading provider documents...');
        const documents = [
            { providerId: 'provider_profile_001', docs: ['license', 'insurance', 'certification'] },
            { providerId: 'provider_profile_002', docs: ['license', 'insurance'] },
            { providerId: 'provider_profile_003', docs: ['license', 'insurance'] },
        ];

        for (const provider of documents) {
            for (const docType of provider.docs) {
                const pdfBuffer = createPDFFile(
                    `${docType.toUpperCase()} DOCUMENT`,
                    `This is a sample ${docType} document for ${provider.providerId}`
                );
                await uploadFile(
                    `providers/${provider.providerId}/documents/${docType}.pdf`,
                    pdfBuffer, { contentType: 'application/pdf' }
                );
            }
        }

        // 6. Order Files
        console.log('\n📦 Uploading order requirement and completion files...');

        // Order requirements
        const requirementText = createTextFile('Please clean all rooms thoroughly. Pay special attention to kitchen and bathrooms.');
        await uploadFile('orders/order_001/requirements/requirements.txt', requirementText, { contentType: 'text/plain' });

        try {
            const requirementImage = await downloadImage('https://picsum.photos/800/600?random=order_req_1');
            await uploadFile('orders/order_001/requirements/before_photo.jpg', requirementImage, { contentType: 'image/jpeg' });
        } catch (err) {
            console.log('  ⚠ Skipped order requirement image');
        }

        // Order completion
        try {
            const completionImage1 = await downloadImage('https://picsum.photos/800/600?random=order_comp_1');
            await uploadFile('orders/order_001/completion/after_photo1.jpg', completionImage1, { contentType: 'image/jpeg' });

            const completionImage2 = await downloadImage('https://picsum.photos/800/600?random=order_comp_2');
            await uploadFile('orders/order_001/completion/after_photo2.jpg', completionImage2, { contentType: 'image/jpeg' });
        } catch (err) {
            console.log('  ⚠ Skipped order completion images');
        }

        // 7. Dispute Evidence
        console.log('\n⚖️ Uploading dispute evidence...');
        try {
            const disputeImage1 = await downloadImage('https://picsum.photos/800/600?random=dispute_1');
            await uploadFile('disputes/dispute_001/evidence/issue_photo1.jpg', disputeImage1, { contentType: 'image/jpeg' });

            const disputeImage2 = await downloadImage('https://picsum.photos/800/600?random=dispute_2');
            await uploadFile('disputes/dispute_001/evidence/issue_photo2.jpg', disputeImage2, { contentType: 'image/jpeg' });
        } catch (err) {
            console.log('  ⚠ Skipped dispute evidence images');
        }

        const disputeDescription = createTextFile('The oven was not cleaned properly as shown in the attached photos.');
        await uploadFile('disputes/dispute_001/evidence/description.txt', disputeDescription, { contentType: 'text/plain' });

        // 8. Chat Attachments
        console.log('\n💬 Uploading chat attachments...');
        try {
            const chatImage = await downloadImage('https://picsum.photos/800/600?random=chat_1');
            await uploadFile('chat-attachments/chat_001/msg_001/photo.jpg', chatImage, { contentType: 'image/jpeg' });
        } catch (err) {
            console.log('  ⚠ Skipped chat attachment');
        }

        const chatDocument = createTextFile('Service agreement details and pricing breakdown.');
        await uploadFile('chat-attachments/chat_002/msg_005/agreement.txt', chatDocument, { contentType: 'text/plain' });

        // 9. App Assets - Banners
        console.log('\n🎨 Uploading app assets (banners)...');
        try {
            const banner1 = await downloadImage('https://picsum.photos/1200/400?random=banner_1');
            await uploadFile('app-assets/banners/summer_promo.jpg', banner1, { contentType: 'image/jpeg' });

            const banner2 = await downloadImage('https://picsum.photos/1200/400?random=banner_2');
            await uploadFile('app-assets/banners/new_customer_offer.jpg', banner2, { contentType: 'image/jpeg' });
        } catch (err) {
            console.log('  ⚠ Skipped banner images');
        }

        // 10. App Assets - Category Icons
        console.log('\n🏷️ Uploading category icons...');
        const categories = ['cleaning', 'plumbing', 'electrical', 'carpentry', 'painting'];

        for (const category of categories) {
            try {
                const icon = await downloadImage(`https://picsum.photos/200/200?random=cat_${category}`);
                await uploadFile(`app-assets/categories/${category}.jpg`, icon, { contentType: 'image/jpeg' });
            } catch (err) {
                console.log(`  ⚠ Skipped ${category} icon`);
            }
        }

        // 11. Temporary Files (for testing)
        console.log('\n📂 Creating temporary upload folder...');
        const tempFile = createTextFile('This is a temporary file for testing uploads.');
        await uploadFile('temp/test_upload.txt', tempFile, { contentType: 'text/plain' });

        console.log('\n============================================================\n');
        console.log('✅ All storage sample data uploaded successfully!\n');

        console.log('📊 Summary:');
        console.log('  • Customer avatars: 3 files');
        console.log('  • Provider logos: 3 files');
        console.log('  • Service images: 5 main + 9 gallery');
        console.log('  • Provider portfolios: 10 photos');
        console.log('  • Provider documents: 7 PDFs');
        console.log('  • Order files: 5 files');
        console.log('  • Dispute evidence: 3 files');
        console.log('  • Chat attachments: 2 files');
        console.log('  • App banners: 2 images');
        console.log('  • Category icons: 5 images');
        console.log('  • Temporary files: 1 file\n');

        console.log('🎉 Your Firebase Storage is now populated with test data!\n');
        console.log('💡 View files at: http://localhost:4000/storage');

    } catch (error) {
        console.error('\n❌ Error uploading storage data:', error.message);
        process.exit(1);
    }
}

// Run the upload
uploadAllSampleData()
    .then(() => {
        console.log('\n✅ Upload complete!');
        process.exit(0);
    })
    .catch((error) => {
        console.error('\n❌ Upload failed:', error);
        process.exit(1);
    });