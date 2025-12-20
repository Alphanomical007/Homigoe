import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';
import { FieldValue } from 'firebase-admin/firestore';
import PDFDocument from 'pdfkit';

interface InvoiceData {
  bookingId: string;
  customerId: string;
  providerId: string;
}

/**
 * Generates invoice PDF for completed bookings
 * Called from client or triggered automatically
 */
export const generateInvoice = functions
  .region('asia-south1')
  .https.onCall(async (data: InvoiceData, context: any) => {
    // Verify authentication
    if (!context.auth) {
      throw new functions.https.HttpsError(
        'unauthenticated',
        'User must be authenticated'
      );
    }

    const { bookingId } = data;

    if (!bookingId) {
      throw new functions.https.HttpsError(
        'invalid-argument',
        'Missing bookingId'
      );
    }

    try {
      const db = admin.firestore();

      // Get booking details
      const bookingDoc = await db.collection('bookings').doc(bookingId).get();

      if (!bookingDoc.exists) {
        throw new functions.https.HttpsError('not-found', 'Booking not found');
      }

      const booking = bookingDoc.data();

      // Verify user has permission
      if (!booking || (booking.customerId !== context.auth.uid &&
        booking.providerId !== context.auth.uid)) {
        throw new functions.https.HttpsError(
          'permission-denied',
          'User does not have permission to generate this invoice'
        );
      }

      // Get customer, provider, and service details
      const [customerDoc, providerDoc, serviceDoc, paymentDocs] = await Promise.all([
        db.collection('users').doc(booking!.customerId).get(),
        db.collection('providers').doc(booking!.providerId).get(),
        db.collection('services').doc(booking!.serviceId).get(),
        db.collection('payments')
          .where('bookingId', '==', bookingId)
          .where('status', '==', 'completed')
          .limit(1)
          .get(),
      ]);

      const customer = customerDoc.data();
      const provider = providerDoc.data();
      const service = serviceDoc.data();
      const payment = paymentDocs.empty ? null : paymentDocs.docs[0].data();

      // Generate invoice data structure
      const invoiceData = {
        invoiceNumber: `INV-${bookingId.slice(-8).toUpperCase()}`,
        date: new Date().toISOString(),
        booking: {
          id: bookingId,
          date: booking!.scheduledDate?.toDate?.() || new Date(),
          status: booking!.status,
        },
        customer: {
          name: customer?.name || 'N/A',
          email: customer?.email || 'N/A',
          phone: customer?.phone || 'N/A',
        },
        provider: {
          name: provider?.name || 'N/A',
          email: provider?.email || 'N/A',
          phone: provider?.phone || 'N/A',
        },
        service: {
          name: service?.name || 'N/A',
          description: service?.description || 'N/A',
        },
        payment: {
          amount: booking!.totalPrice || 0,
          currency: booking!.currency || 'INR',
          method: payment?.method || 'card',
          status: payment?.status || 'completed',
          paidAt: payment?.completedAt?.toDate?.() || new Date(),
        },
        breakdown: {
          subtotal: booking!.basePrice || 0,
          tax: booking!.tax || 0,
          discount: booking!.discount || 0,
          total: booking!.totalPrice || 0,
        },
      };

      // In a real implementation, you would generate a PDF here
      // For now, we'll store the invoice data in Firestore
      const invoiceRef = await db.collection('invoices').add({
        ...invoiceData,
        bookingId,
        customerId: booking!.customerId,
        providerId: booking!.providerId,
        createdAt: FieldValue.serverTimestamp(),
      });

      // Generate PDF
      const pdfBuffer = await generatePDF(invoiceData);

      // Upload to Storage
      const bucket = admin.storage().bucket();
      const filePath = `invoices/${bookingId}/${invoiceRef.id}.pdf`;
      const file = bucket.file(filePath);

      await file.save(pdfBuffer, {
        metadata: { contentType: 'application/pdf' }
      });

      // Make the file publicly accessible (optional, or generate signed URL)
      // await file.makePublic(); 
      // const publicUrl = file.publicUrl();

      // Get a signed URL for 1 hour for immediate download if needed
      const [signedUrl] = await file.getSignedUrl({
        action: 'read',
        expires: Date.now() + 60 * 60 * 1000,
      });

      // Update invoice with storage path and signed URL
      await invoiceRef.update({
        storagePath: filePath,
        pdfUrl: signedUrl, // Note: This expires. 
        updatedAt: FieldValue.serverTimestamp(),
      });

      return {
        success: true,
        invoiceId: invoiceRef.id,
        invoiceData,
        message: 'Invoice generated successfully',
      };
    } catch (error) {
      functions.logger.error('Error generating invoice:', error);
      throw new functions.https.HttpsError(
        'internal',
        'Failed to generate invoice',
        error
      );
    }
  });

const generatePDF = (data: any): Promise<Buffer> => {
  return new Promise((resolve, reject) => {
    try {
      const doc = new PDFDocument({ margin: 50 });
      const buffers: Buffer[] = [];

      doc.on('data', buffers.push.bind(buffers));
      doc.on('end', () => resolve(Buffer.concat(buffers)));
      doc.on('error', reject);

      // Header
      doc.fontSize(20).text('INVOICE', { align: 'center' });
      doc.moveDown();

      // Meta
      doc.fontSize(10).text(`Invoice #: ${data.invoiceNumber}`);
      doc.text(`Date: ${new Date(data.date).toLocaleDateString()}`);
      doc.moveDown();

      // Parties
      doc.fontSize(12).text('Billed To:', { underline: true });
      doc.fontSize(10).text(data.customer.name);
      doc.text(data.customer.email);
      doc.text(data.customer.phone);
      doc.moveDown();

      doc.fontSize(12).text('Provider:', { underline: true });
      doc.fontSize(10).text(data.provider.name);
      doc.text(data.provider.service.name);
      doc.moveDown();

      // Service Details
      doc.fontSize(12).text('Service Details:', { underline: true });
      doc.fontSize(10).text(`${data.service.name} - ${data.service.description}`);
      doc.moveDown();

      // Breakdown
      doc.text('------------------------------------------------');
      doc.text(`Subtotal: ${data.breakdown.subtotal.toFixed(2)} ${data.payment.currency}`);
      doc.text(`Tax: ${data.breakdown.tax.toFixed(2)} ${data.payment.currency}`);
      doc.text(`Discount: -${data.breakdown.discount.toFixed(2)} ${data.payment.currency}`);
      doc.moveDown();

      doc.fontSize(14).font('Helvetica-Bold').text(`Total: ${data.breakdown.total.toFixed(2)} ${data.payment.currency}`, { align: 'right' });

      doc.end();
    } catch (e) {
      reject(e);
    }
  });
};
