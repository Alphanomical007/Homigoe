"use strict";
/**
 * MCP (Model Context Protocol) Server for Homigoe Firebase Integration
 * Provides secure access to Firebase services through MCP protocol
 */
var __createBinding = (this && this.__createBinding) || (Object.create ? (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    var desc = Object.getOwnPropertyDescriptor(m, k);
    if (!desc || ("get" in desc ? !m.__esModule : desc.writable || desc.configurable)) {
      desc = { enumerable: true, get: function() { return m[k]; } };
    }
    Object.defineProperty(o, k2, desc);
}) : (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    o[k2] = m[k];
}));
var __setModuleDefault = (this && this.__setModuleDefault) || (Object.create ? (function(o, v) {
    Object.defineProperty(o, "default", { enumerable: true, value: v });
}) : function(o, v) {
    o["default"] = v;
});
var __importStar = (this && this.__importStar) || (function () {
    var ownKeys = function(o) {
        ownKeys = Object.getOwnPropertyNames || function (o) {
            var ar = [];
            for (var k in o) if (Object.prototype.hasOwnProperty.call(o, k)) ar[ar.length] = k;
            return ar;
        };
        return ownKeys(o);
    };
    return function (mod) {
        if (mod && mod.__esModule) return mod;
        var result = {};
        if (mod != null) for (var k = ownKeys(mod), i = 0; i < k.length; i++) if (k[i] !== "default") __createBinding(result, mod, k[i]);
        __setModuleDefault(result, mod);
        return result;
    };
})();
Object.defineProperty(exports, "__esModule", { value: true });
const admin = __importStar(require("firebase-admin"));
const index_js_1 = require("@modelcontextprotocol/sdk/server/index.js");
const stdio_js_1 = require("@modelcontextprotocol/sdk/server/stdio.js");
const types_js_1 = require("@modelcontextprotocol/sdk/types.js");
// Initialize Firebase Admin
const initializeFirebase = () => {
    if (!admin.apps.length) {
        admin.initializeApp({
            projectId: process.env.FIREBASE_PROJECT_ID || 'homigoe-local',
        });
    }
    return admin;
};
// MCP Server Setup
class HomigoeMCPServer {
    constructor() {
        this.server = new index_js_1.Server({
            name: 'homigoe-firebase-mcp',
            version: '1.0.0',
        }, {
            capabilities: {
                tools: {},
                resources: {},
            },
        });
        this.firebaseAdmin = initializeFirebase();
        this.setupHandlers();
    }
    setupHandlers() {
        // List available tools
        this.server.setRequestHandler(types_js_1.ListToolsRequestSchema, async () => ({
            tools: [
                {
                    name: 'firestore_query',
                    description: 'Query Firestore collections with filters',
                    inputSchema: {
                        type: 'object',
                        properties: {
                            collection: { type: 'string', description: 'Collection path' },
                            filters: {
                                type: 'array',
                                items: {
                                    type: 'object',
                                    properties: {
                                        field: { type: 'string' },
                                        operator: { type: 'string', enum: ['==', '!=', '<', '<=', '>', '>=', 'in', 'array-contains'] },
                                        value: {},
                                    },
                                },
                            },
                            limit: { type: 'number', default: 100 },
                        },
                        required: ['collection'],
                    },
                },
                {
                    name: 'firestore_write',
                    description: 'Write or update documents in Firestore',
                    inputSchema: {
                        type: 'object',
                        properties: {
                            collection: { type: 'string' },
                            documentId: { type: 'string' },
                            data: { type: 'object' },
                            merge: { type: 'boolean', default: true },
                        },
                        required: ['collection', 'data'],
                    },
                },
                {
                    name: 'firestore_delete',
                    description: 'Delete documents from Firestore',
                    inputSchema: {
                        type: 'object',
                        properties: {
                            collection: { type: 'string' },
                            documentId: { type: 'string' },
                        },
                        required: ['collection', 'documentId'],
                    },
                },
                {
                    name: 'auth_list_users',
                    description: 'List Firebase Auth users',
                    inputSchema: {
                        type: 'object',
                        properties: {
                            maxResults: { type: 'number', default: 100 },
                            pageToken: { type: 'string' },
                        },
                    },
                },
                {
                    name: 'auth_get_user',
                    description: 'Get user by UID or email',
                    inputSchema: {
                        type: 'object',
                        properties: {
                            uid: { type: 'string' },
                            email: { type: 'string' },
                        },
                    },
                },
                {
                    name: 'storage_list',
                    description: 'List files in Firebase Storage',
                    inputSchema: {
                        type: 'object',
                        properties: {
                            path: { type: 'string', default: '' },
                            maxResults: { type: 'number', default: 100 },
                        },
                    },
                },
                {
                    name: 'get_emulator_status',
                    description: 'Check Firebase Emulator status',
                    inputSchema: { type: 'object', properties: {} },
                },
            ],
        }));
        // Handle tool calls
        this.server.setRequestHandler(types_js_1.CallToolRequestSchema, async (request) => {
            const { name, arguments: args } = request.params;
            try {
                switch (name) {
                    case 'firestore_query':
                        return await this.handleFirestoreQuery(args);
                    case 'firestore_write':
                        return await this.handleFirestoreWrite(args);
                    case 'firestore_delete':
                        return await this.handleFirestoreDelete(args);
                    case 'auth_list_users':
                        return await this.handleAuthListUsers(args);
                    case 'auth_get_user':
                        return await this.handleAuthGetUser(args);
                    case 'storage_list':
                        return await this.handleStorageList(args);
                    case 'get_emulator_status':
                        return await this.handleEmulatorStatus();
                    default:
                        throw new Error(`Unknown tool: ${name}`);
                }
            }
            catch (error) {
                return {
                    content: [
                        {
                            type: 'text',
                            text: `Error: ${error instanceof Error ? error.message : String(error)}`,
                        },
                    ],
                    isError: true,
                };
            }
        });
        // List resources
        this.server.setRequestHandler(types_js_1.ListResourcesRequestSchema, async () => ({
            resources: [
                {
                    uri: 'firebase://firestore/collections',
                    name: 'Firestore Collections',
                    mimeType: 'application/json',
                },
                {
                    uri: 'firebase://auth/users',
                    name: 'Auth Users',
                    mimeType: 'application/json',
                },
                {
                    uri: 'firebase://storage/files',
                    name: 'Storage Files',
                    mimeType: 'application/json',
                },
            ],
        }));
    }
    // Tool Handlers
    async handleFirestoreQuery(args) {
        const { collection, filters = [], limit = 100 } = args;
        const db = this.firebaseAdmin.firestore();
        let query = db.collection(collection);
        // Apply filters
        for (const filter of filters) {
            query = query.where(filter.field, filter.operator, filter.value);
        }
        query = query.limit(limit);
        const snapshot = await query.get();
        const docs = snapshot.docs.map((doc) => ({
            id: doc.id,
            data: doc.data(),
        }));
        return {
            content: [
                {
                    type: 'text',
                    text: JSON.stringify(docs, null, 2),
                },
            ],
        };
    }
    async handleFirestoreWrite(args) {
        const { collection, documentId, data, merge = true } = args;
        const db = this.firebaseAdmin.firestore();
        const collectionRef = db.collection(collection);
        if (documentId) {
            await collectionRef.doc(documentId).set(data, { merge });
            return {
                content: [
                    {
                        type: 'text',
                        text: `Document ${documentId} written to ${collection}`,
                    },
                ],
            };
        }
        else {
            const docRef = await collectionRef.add(data);
            return {
                content: [
                    {
                        type: 'text',
                        text: `Document created with ID: ${docRef.id}`,
                    },
                ],
            };
        }
    }
    async handleFirestoreDelete(args) {
        const { collection, documentId } = args;
        const db = this.firebaseAdmin.firestore();
        await db.collection(collection).doc(documentId).delete();
        return {
            content: [
                {
                    type: 'text',
                    text: `Document ${documentId} deleted from ${collection}`,
                },
            ],
        };
    }
    async handleAuthListUsers(args) {
        const { maxResults = 100, pageToken } = args;
        const result = await this.firebaseAdmin.auth().listUsers(maxResults, pageToken);
        return {
            content: [
                {
                    type: 'text',
                    text: JSON.stringify({
                        users: result.users.map((u) => ({
                            uid: u.uid,
                            email: u.email,
                            displayName: u.displayName,
                            phoneNumber: u.phoneNumber,
                            disabled: u.disabled,
                        })),
                        pageToken: result.pageToken,
                    }, null, 2),
                },
            ],
        };
    }
    async handleAuthGetUser(args) {
        const { uid, email } = args;
        let user;
        if (uid) {
            user = await this.firebaseAdmin.auth().getUser(uid);
        }
        else if (email) {
            user = await this.firebaseAdmin.auth().getUserByEmail(email);
        }
        else {
            throw new Error('Either uid or email must be provided');
        }
        return {
            content: [
                {
                    type: 'text',
                    text: JSON.stringify(user.toJSON(), null, 2),
                },
            ],
        };
    }
    async handleStorageList(args) {
        const { path = '', maxResults = 100 } = args;
        const bucket = this.firebaseAdmin.storage().bucket();
        const [files] = await bucket.getFiles({
            prefix: path,
            maxResults,
        });
        return {
            content: [
                {
                    type: 'text',
                    text: JSON.stringify(files.map((f) => ({
                        name: f.name,
                        size: f.metadata.size,
                        contentType: f.metadata.contentType,
                        updated: f.metadata.updated,
                    })), null, 2),
                },
            ],
        };
    }
    async handleEmulatorStatus() {
        const emulatorHost = process.env.FIRESTORE_EMULATOR_HOST;
        const authHost = process.env.FIREBASE_AUTH_EMULATOR_HOST;
        const storageHost = process.env.FIREBASE_STORAGE_EMULATOR_HOST;
        return {
            content: [
                {
                    type: 'text',
                    text: JSON.stringify({
                        status: 'running',
                        emulators: {
                            firestore: emulatorHost || 'not configured',
                            auth: authHost || 'not configured',
                            storage: storageHost || 'not configured',
                        },
                        projectId: process.env.FIREBASE_PROJECT_ID,
                    }, null, 2),
                },
            ],
        };
    }
    async run() {
        const transport = new stdio_js_1.StdioServerTransport();
        await this.server.connect(transport);
        console.error('Homigoe MCP Server running on stdio');
    }
}
// Start server
const server = new HomigoeMCPServer();
server.run().catch(console.error);
//# sourceMappingURL=mcp-server.js.map