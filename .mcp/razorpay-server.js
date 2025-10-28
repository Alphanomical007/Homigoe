#!/usr/bin/env node

/**
 * Razorpay MCP Server
 * Provides payment integration tools for Razorpay
 */

const { Server } = require('@modelcontextprotocol/sdk/server/index.js');
const { StdioServerTransport } = require('@modelcontextprotocol/sdk/server/stdio.js');
const {
  CallToolRequestSchema,
  ListToolsRequestSchema,
} = require('@modelcontextprotocol/sdk/types.js');

class RazorpayServer {
  constructor() {
    this.server = new Server(
      {
        name: 'razorpay-helper',
        version: '2.0.0',
      },
      {
        capabilities: {
          tools: {},
        },
      }
    );

    this.keyId = process.env.RAZORPAY_KEY_ID || 'test_key_id';
    this.keySecret = process.env.RAZORPAY_KEY_SECRET || 'test_key_secret';
    
    // Smart caching for code snippets
    this.cache = new Map();
    this.cacheExpiry = 300000; // 5 minutes for code templates
    
    this.setupToolHandlers();
    
    this.server.onerror = (error) => console.error('[MCP Error]', error);
    process.on('SIGINT', async () => {
      await this.server.close();
      process.exit(0);
    });
  }

  getCached(key) {
    const cached = this.cache.get(key);
    if (cached && Date.now() - cached.timestamp < this.cacheExpiry) {
      return cached.data;
    }
    return null;
  }

  setCache(key, data) {
    this.cache.set(key, { data, timestamp: Date.now() });
    // Auto-cleanup if cache grows too large
    if (this.cache.size > 50) {
      const firstKey = this.cache.keys().next().value;
      this.cache.delete(firstKey);
    }
  }

  setupToolHandlers() {
    this.server.setRequestHandler(ListToolsRequestSchema, async () => ({
      tools: [
        {
          name: 'generate_payment_snippet',
          description: 'Generate Razorpay payment integration code for Flutter',
          inputSchema: {
            type: 'object',
            properties: {
              amount: {
                type: 'number',
                description: 'Payment amount in INR (will be converted to paise)',
              },
              currency: {
                type: 'string',
                description: 'Currency code (default: INR)',
              },
              description: {
                type: 'string',
                description: 'Payment description',
              },
              platform: {
                type: 'string',
                enum: ['flutter', 'web', 'nodejs'],
                description: 'Target platform',
              },
            },
            required: ['amount', 'platform'],
          },
        },
        {
          name: 'generate_order_creation',
          description: 'Generate code for creating Razorpay order',
          inputSchema: {
            type: 'object',
            properties: {
              platform: {
                type: 'string',
                enum: ['firebase-function', 'nodejs', 'flutter'],
                description: 'Platform for order creation',
              },
            },
            required: ['platform'],
          },
        },
        {
          name: 'generate_webhook_handler',
          description: 'Generate webhook handler for payment verification',
          inputSchema: {
            type: 'object',
            properties: {
              platform: {
                type: 'string',
                enum: ['firebase-function', 'nodejs', 'express'],
                description: 'Platform for webhook handler',
              },
            },
            required: ['platform'],
          },
        },
        {
          name: 'generate_payment_verification',
          description: 'Generate payment signature verification code',
          inputSchema: {
            type: 'object',
            properties: {
              platform: {
                type: 'string',
                enum: ['firebase-function', 'nodejs', 'flutter'],
                description: 'Platform for verification',
              },
            },
            required: ['platform'],
          },
        },
        {
          name: 'get_integration_guide',
          description: 'Get step-by-step Razorpay integration guide',
          inputSchema: {
            type: 'object',
            properties: {
              appType: {
                type: 'string',
                enum: ['customer', 'provider', 'admin'],
                description: 'Type of application',
              },
            },
            required: ['appType'],
          },
        },
      ],
    }));

    this.server.setRequestHandler(CallToolRequestSchema, async (request) => {
      const { name, arguments: args } = request.params;

      try {
        switch (name) {
          case 'generate_payment_snippet':
            return await this.generatePaymentSnippet(args);
          case 'generate_order_creation':
            return await this.generateOrderCreation(args);
          case 'generate_webhook_handler':
            return await this.generateWebhookHandler(args);
          case 'generate_payment_verification':
            return await this.generatePaymentVerification(args);
          case 'get_integration_guide':
            return await this.getIntegrationGuide(args);
          default:
            throw new Error(`Unknown tool: ${name}`);
        }
      } catch (error) {
        return {
          content: [
            {
              type: 'text',
              text: `Error: ${error.message}`,
            },
          ],
          isError: true,
        };
      }
    });
  }

  async generatePaymentSnippet(args) {
    const { amount, currency = 'INR', description = 'Payment', platform } = args;
    const cacheKey = `snippet_${platform}_${amount}`;
    
    // Check cache first
    const cached = this.getCached(cacheKey);
    if (cached) {
      return cached;
    }
    
    const amountInPaise = Math.round(amount * 100);

    let code = '';

    if (platform === 'flutter') {
      code = `
// Add to pubspec.yaml:
// razorpay_flutter: ^1.3.7

import 'package:razorpay_flutter/razorpay_flutter.dart';

class RazorpayPaymentService {
  late Razorpay _razorpay;

  void initializeRazorpay() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void openCheckout(String orderId) {
    var options = {
      'key': '${this.keyId}',
      'amount': ${amountInPaise}, // Amount in paise
      'currency': '${currency}',
      'name': 'Homigo',
      'description': '${description}',
      'order_id': orderId, // Generate this from backend
      'prefill': {
        'contact': '9999999999',
        'email': 'user@example.com'
      },
      'theme': {
        'color': '#2196F3'
      }
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Error: \${e.toString()}');
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    // Verify payment on backend
    print('Payment Success: \${response.paymentId}');
    print('Order ID: \${response.orderId}');
    print('Signature: \${response.signature}');
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    print('Payment Error: \${response.code} - \${response.message}');
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    print('External Wallet: \${response.walletName}');
  }

  void dispose() {
    _razorpay.clear();
  }
}
`;
    } else if (platform === 'web') {
      code = `
<script src="https://checkout.razorpay.com/v1/checkout.js"></script>

<script>
function initiatePayment(orderId) {
  var options = {
    "key": "${this.keyId}",
    "amount": ${amountInPaise},
    "currency": "${currency}",
    "name": "Homigo",
    "description": "${description}",
    "order_id": orderId,
    "handler": function (response) {
      // Send to backend for verification
      verifyPayment({
        razorpay_payment_id: response.razorpay_payment_id,
        razorpay_order_id: response.razorpay_order_id,
        razorpay_signature: response.razorpay_signature
      });
    },
    "prefill": {
      "name": "Customer Name",
      "email": "customer@example.com",
      "contact": "9999999999"
    },
    "theme": {
      "color": "#2196F3"
    }
  };
  
  var rzp = new Razorpay(options);
  rzp.open();
}
</script>
`;
    }

    return {
      content: [
        {
          type: 'text',
          text: code,
        },
      ],
    };
  }

  async generateOrderCreation(args) {
    const { platform } = args;

    let code = '';

    if (platform === 'firebase-function') {
      code = `
// cloud_functions/src/payments/createOrder.ts

import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';
import Razorpay from 'razorpay';

const razorpay = new Razorpay({
  key_id: process.env.RAZORPAY_KEY_ID || '',
  key_secret: process.env.RAZORPAY_KEY_SECRET || '',
});

export const createRazorpayOrder = functions.https.onCall(async (data, context) => {
  // Verify authentication
  if (!context.auth) {
    throw new functions.https.HttpsError(
      'unauthenticated',
      'User must be authenticated'
    );
  }

  const { amount, bookingId, currency = 'INR' } = data;

  try {
    // Create order in Razorpay
    const order = await razorpay.orders.create({
      amount: Math.round(amount * 100), // Convert to paise
      currency,
      receipt: \`booking_\${bookingId}\`,
      notes: {
        bookingId,
        userId: context.auth.uid,
      },
    });

    // Store order in Firestore
    await admin.firestore().collection('payment_orders').doc(order.id).set({
      orderId: order.id,
      bookingId,
      userId: context.auth.uid,
      amount: order.amount,
      currency: order.currency,
      status: 'created',
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    return {
      success: true,
      orderId: order.id,
      amount: order.amount,
      currency: order.currency,
    };
  } catch (error: any) {
    console.error('Error creating Razorpay order:', error);
    throw new functions.https.HttpsError(
      'internal',
      'Failed to create payment order',
      error.message
    );
  }
});
`;
    }

    return {
      content: [
        {
          type: 'text',
          text: code,
        },
      ],
    };
  }

  async generateWebhookHandler(args) {
    const { platform } = args;

    let code = '';

    if (platform === 'firebase-function') {
      code = `
// cloud_functions/src/webhooks/razorpayWebhook.ts

import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';
import crypto from 'crypto';

export const razorpayWebhook = functions.https.onRequest(async (req, res) => {
  const webhookSecret = process.env.RAZORPAY_WEBHOOK_SECRET || '';
  
  // Verify webhook signature
  const signature = req.headers['x-razorpay-signature'] as string;
  const body = JSON.stringify(req.body);
  
  const expectedSignature = crypto
    .createHmac('sha256', webhookSecret)
    .update(body)
    .digest('hex');

  if (signature !== expectedSignature) {
    console.error('Invalid webhook signature');
    return res.status(400).send('Invalid signature');
  }

  const event = req.body.event;
  const payload = req.body.payload.payment.entity;

  try {
    switch (event) {
      case 'payment.authorized':
        await handlePaymentAuthorized(payload);
        break;
      case 'payment.captured':
        await handlePaymentCaptured(payload);
        break;
      case 'payment.failed':
        await handlePaymentFailed(payload);
        break;
      default:
        console.log(\`Unhandled event: \${event}\`);
    }

    res.status(200).send('Webhook processed');
  } catch (error) {
    console.error('Error processing webhook:', error);
    res.status(500).send('Internal server error');
  }
});

async function handlePaymentCaptured(payment: any) {
  const orderId = payment.order_id;
  const paymentId = payment.id;

  // Update payment order status
  await admin.firestore()
    .collection('payment_orders')
    .doc(orderId)
    .update({
      status: 'captured',
      paymentId,
      capturedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

  // Get booking ID from order
  const orderDoc = await admin.firestore()
    .collection('payment_orders')
    .doc(orderId)
    .get();

  if (orderDoc.exists) {
    const { bookingId } = orderDoc.data()!;

    // Update booking status
    await admin.firestore()
      .collection('bookings')
      .doc(bookingId)
      .update({
        paymentStatus: 'paid',
        status: 'confirmed',
        paymentId,
        paidAt: admin.firestore.FieldValue.serverTimestamp(),
      });
  }
}

async function handlePaymentAuthorized(payment: any) {
  console.log('Payment authorized:', payment.id);
}

async function handlePaymentFailed(payment: any) {
  const orderId = payment.order_id;

  await admin.firestore()
    .collection('payment_orders')
    .doc(orderId)
    .update({
      status: 'failed',
      error: payment.error_description,
      failedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
}
`;
    }

    return {
      content: [
        {
          type: 'text',
          text: code,
        },
      ],
    };
  }

  async generatePaymentVerification(args) {
    const { platform } = args;

    let code = '';

    if (platform === 'firebase-function') {
      code = `
// cloud_functions/src/payments/verifyPayment.ts

import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';
import crypto from 'crypto';

export const verifyRazorpayPayment = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      'unauthenticated',
      'User must be authenticated'
    );
  }

  const { razorpay_payment_id, razorpay_order_id, razorpay_signature } = data;

  try {
    // Verify signature
    const text = \`\${razorpay_order_id}|\${razorpay_payment_id}\`;
    const expectedSignature = crypto
      .createHmac('sha256', process.env.RAZORPAY_KEY_SECRET || '')
      .update(text)
      .digest('hex');

    const isValid = expectedSignature === razorpay_signature;

    if (!isValid) {
      throw new functions.https.HttpsError(
        'invalid-argument',
        'Invalid payment signature'
      );
    }

    // Update payment status in Firestore
    await admin.firestore()
      .collection('payment_orders')
      .doc(razorpay_order_id)
      .update({
        status: 'verified',
        paymentId: razorpay_payment_id,
        signature: razorpay_signature,
        verifiedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

    return {
      success: true,
      verified: true,
      paymentId: razorpay_payment_id,
    };
  } catch (error: any) {
    console.error('Payment verification error:', error);
    throw new functions.https.HttpsError(
      'internal',
      'Payment verification failed',
      error.message
    );
  }
});
`;
    }

    return {
      content: [
        {
          type: 'text',
          text: code,
        },
      ],
    };
  }

  async getIntegrationGuide(args) {
    const { appType } = args;

    const guide = `
# Razorpay Integration Guide - ${appType.toUpperCase()} App

## 1. Setup Dependencies

### Flutter App (pubspec.yaml)
\`\`\`yaml
dependencies:
  razorpay_flutter: ^1.3.7
\`\`\`

### Firebase Functions (package.json)
\`\`\`json
{
  "dependencies": {
    "razorpay": "^2.9.2"
  }
}
\`\`\`

## 2. Environment Variables

Create \`.env\` file in cloud_functions:
\`\`\`
RAZORPAY_KEY_ID=rzp_test_xxxxx
RAZORPAY_KEY_SECRET=your_secret_key
RAZORPAY_WEBHOOK_SECRET=your_webhook_secret
\`\`\`

## 3. Implementation Steps

### Step 1: Create Payment Order (Backend)
- Use Firebase Cloud Function to create Razorpay order
- Store order details in Firestore

### Step 2: Open Razorpay Checkout (Frontend)
- Pass order ID to Razorpay SDK
- Handle success/failure callbacks

### Step 3: Verify Payment (Backend)
- Verify signature on backend
- Update booking status
- Send confirmation

### Step 4: Handle Webhooks (Backend)
- Set up webhook endpoint
- Process payment status updates
- Handle failures/refunds

## 4. Testing

Use Razorpay test credentials:
- Key ID: rzp_test_xxxxx
- Test cards: 4111 1111 1111 1111
- Any future expiry date
- Any CVV

## 5. Security Best Practices

✅ Never expose key_secret on frontend
✅ Always verify signature on backend
✅ Use webhooks for reliable status updates
✅ Implement idempotency for order creation
✅ Log all transactions for audit trail

## 6. Error Handling

Common errors and solutions:
- Invalid signature: Check key_secret
- Order not found: Verify order creation
- Payment failed: Show user-friendly message
- Network errors: Implement retry logic

## 7. Go Live Checklist

- [ ] Replace test keys with live keys
- [ ] Set up webhook URL
- [ ] Test with real transactions
- [ ] Configure auto-refunds
- [ ] Set up payment reconciliation
`;

    return {
      content: [
        {
          type: 'text',
          text: guide,
        },
      ],
    };
  }

  async run() {
    const transport = new StdioServerTransport();
    await this.server.connect(transport);
    console.error('Razorpay MCP server running on stdio');
  }
}

const server = new RazorpayServer();
server.run().catch(console.error);
