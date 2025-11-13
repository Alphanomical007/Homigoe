import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';
import { FieldValue } from 'firebase-admin/firestore';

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

      // TODO: Generate actual PDF and upload to Storage
      // const pdfUrl = await generatePDF(invoiceData);
      // await storage.bucket().file(`invoices/${invoiceRef.id}.pdf`).save(pdfBuffer);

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
