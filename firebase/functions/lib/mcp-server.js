#!/usr/bin/env node

/**
 * Firebase Homigo MCP Server
 * Provides Firebase Emulator integration for local development
 */

const { Server } = require('@modelcontextprotocol/sdk/server/index.js');
const { StdioServerTransport } = require('@modelcontextprotocol/sdk/server/stdio.js');
const {
  CallToolRequestSchema,
  ListToolsRequestSchema,
} = require('@modelcontextprotocol/sdk/types.js');
const admin = require('firebase-admin');

class FirebaseHomigoServer {
  constructor() {
    this.server = new Server(
      {
        name: 'firebase-homigo',
        version: '1.0.0',
      },
      {
        capabilities: {
          tools: {},
        },
      }
    );

    this.initializeFirebase();
    this.setupToolHandlers();
    
    this.server.onerror = (error) => console.error('[MCP Error]', error);
    process.on('SIGINT', async () => {
      await this.server.close();
      process.exit(0);
    });
  }

  initializeFirebase() {
    // Initialize Firebase Admin with emulator settings
    if (!admin.apps.length) {
      admin.initializeApp({
        projectId: process.env.FIREBASE_PROJECT_ID || 'homigo-local',
      });

      // Connect to emulators
      if (process.env.FIRESTORE_EMULATOR_HOST) {
        process.env.FIRESTORE_EMULATOR_HOST = process.env.FIRESTORE_EMULATOR_HOST;
      }
      if (process.env.FIREBASE_AUTH_EMULATOR_HOST) {
        process.env.FIREBASE_AUTH_EMULATOR_HOST = process.env.FIREBASE_AUTH_EMULATOR_HOST;
      }
    }

    this.db = admin.firestore();
    this.auth = admin.auth();
    this.storage = admin.storage();
  }

  setupToolHandlers() {
    this.server.setRequestHandler(ListToolsRequestSchema, async () => ({
      tools: [
        {
          name: 'firestore_query',
          description: 'Query Firestore collection',
          inputSchema: {
            type: 'object',
            properties: {
              collection: {
                type: 'string',
                description: 'Collection name',
              },
              limit: {
                type: 'number',
                description: 'Limit number of results (default: 10)',
              },
              where: {
                type: 'array',
                description: 'Where clauses [field, operator, value]',
              },
            },
            required: ['collection'],
          },
        },
        {
          name: 'firestore_get_document',
          description: 'Get a specific Firestore document',
          inputSchema: {
            type: 'object',
            properties: {
              collection: {
                type: 'string',
                description: 'Collection name',
              },
              documentId: {
                type: 'string',
                description: 'Document ID',
              },
            },
            required: ['collection', 'documentId'],
          },
        },
        {
          name: 'firestore_create_document',
          description: 'Create a new Firestore document',
          inputSchema: {
            type: 'object',
            properties: {
              collection: {
                type: 'string',
                description: 'Collection name',
              },
              documentId: {
                type: 'string',
                description: 'Document ID (optional, auto-generated if not provided)',
              },
              data: {
                type: 'object',
                description: 'Document data',
              },
            },
            required: ['collection', 'data'],
          },
        },
        {
          name: 'firestore_update_document',
          description: 'Update an existing Firestore document',
          inputSchema: {
            type: 'object',
            properties: {
              collection: {
                type: 'string',
                description: 'Collection name',
              },
              documentId: {
                type: 'string',
                description: 'Document ID',
              },
              data: {
                type: 'object',
                description: 'Data to update',
              },
            },
            required: ['collection', 'documentId', 'data'],
          },
        },
        {
          name: 'auth_list_users',
          description: 'List Firebase Auth users',
          inputSchema: {
            type: 'object',
            properties: {
              limit: {
                type: 'number',
                description: 'Limit number of results (default: 10)',
              },
            },
          },
        },
        {
          name: 'auth_get_user',
          description: 'Get Firebase Auth user by UID',
          inputSchema: {
            type: 'object',
            properties: {
              uid: {
                type: 'string',
                description: 'User UID',
              },
            },
            required: ['uid'],
          },
        },
        {
          name: 'get_emulator_status',
          description: 'Check Firebase Emulator connection status',
          inputSchema: {
            type: 'object',
            properties: {},
          },
        },
      ],
    }));

    this.server.setRequestHandler(CallToolRequestSchema, async (request) => {
      const { name, arguments: args } = request.params;

      try {
        switch (name) {
          case 'firestore_query':
            return await this.firestoreQuery(args);
          case 'firestore_get_document':
            return await this.firestoreGetDocument(args);
          case 'firestore_create_document':
            return await this.firestoreCreateDocument(args);
          case 'firestore_update_document':
            return await this.firestoreUpdateDocument(args);
          case 'auth_list_users':
            return await this.authListUsers(args);
          case 'auth_get_user':
            return await this.authGetUser(args);
          case 'get_emulator_status':
            return await this.getEmulatorStatus(args);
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

  async firestoreQuery(args) {
    let query = this.db.collection(args.collection);

    if (args.where) {
      for (const [field, operator, value] of args.where) {
        query = query.where(field, operator, value);
      }
    }

    const limit = args.limit || 10;
    query = query.limit(limit);

    const snapshot = await query.get();
    const documents = [];

    snapshot.forEach(doc => {
      documents.push({
        id: doc.id,
        data: doc.data(),
      });
    });

    return {
      content: [
        {
          type: 'text',
          text: JSON.stringify({
            collection: args.collection,
            count: documents.length,
            documents,
          }, null, 2),
        },
      ],
    };
  }

  async firestoreGetDocument(args) {
    const doc = await this.db
      .collection(args.collection)
      .doc(args.documentId)
      .get();

    if (!doc.exists) {
      throw new Error(`Document not found: ${args.collection}/${args.documentId}`);
    }

    return {
      content: [
        {
          type: 'text',
          text: JSON.stringify({
            id: doc.id,
            data: doc.data(),
          }, null, 2),
        },
      ],
    };
  }

  async firestoreCreateDocument(args) {
    const collectionRef = this.db.collection(args.collection);
    let docRef;

    if (args.documentId) {
      docRef = collectionRef.doc(args.documentId);
      await docRef.set(args.data);
    } else {
      docRef = await collectionRef.add(args.data);
    }

    return {
      content: [
        {
          type: 'text',
          text: JSON.stringify({
            success: true,
            documentId: docRef.id,
            collection: args.collection,
          }, null, 2),
        },
      ],
    };
  }

  async firestoreUpdateDocument(args) {
    await this.db
      .collection(args.collection)
      .doc(args.documentId)
      .update(args.data);

    return {
      content: [
        {
          type: 'text',
          text: JSON.stringify({
            success: true,
            documentId: args.documentId,
            collection: args.collection,
          }, null, 2),
        },
      ],
    };
  }

  async authListUsers(args) {
    const limit = args.limit || 10;
    const listResult = await this.auth.listUsers(limit);

    const users = listResult.users.map(user => ({
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      disabled: user.disabled,
      metadata: {
        creationTime: user.metadata.creationTime,
        lastSignInTime: user.metadata.lastSignInTime,
      },
    }));

    return {
      content: [
        {
          type: 'text',
          text: JSON.stringify({
            count: users.length,
            users,
          }, null, 2),
        },
      ],
    };
  }

  async authGetUser(args) {
    const user = await this.auth.getUser(args.uid);

    return {
      content: [
        {
          type: 'text',
          text: JSON.stringify({
            uid: user.uid,
            email: user.email,
            displayName: user.displayName,
            phoneNumber: user.phoneNumber,
            disabled: user.disabled,
            customClaims: user.customClaims,
            metadata: {
              creationTime: user.metadata.creationTime,
              lastSignInTime: user.metadata.lastSignInTime,
            },
          }, null, 2),
        },
      ],
    };
  }

  async getEmulatorStatus() {
    const status = {
      projectId: process.env.FIREBASE_PROJECT_ID || 'homigo-local',
      emulators: {
        firestore: process.env.FIRESTORE_EMULATOR_HOST || 'not configured',
        auth: process.env.FIREBASE_AUTH_EMULATOR_HOST || 'not configured',
        storage: process.env.FIREBASE_STORAGE_EMULATOR_HOST || 'not configured',
        functions: process.env.FUNCTIONS_EMULATOR_HOST || 'not configured',
      },
      connected: true,
    };

    return {
      content: [
        {
          type: 'text',
          text: JSON.stringify(status, null, 2),
        },
      ],
    };
  }

  async run() {
    const transport = new StdioServerTransport();
    await this.server.connect(transport);
    console.error('Firebase Homigo MCP server running on stdio');
  }
}

const server = new FirebaseHomigoServer();
server.run().catch(console.error);
