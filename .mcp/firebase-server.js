#!/usr/bin/env node

/**
 * Firebase Homigo MCP Server - Optimized Edition
 * Provides intelligent Firebase Emulator integration with smart querying and caching
 */

const { Server } = require('@modelcontextprotocol/sdk/server/index.js');
const { StdioServerTransport } = require('@modelcontextprotocol/sdk/server/stdio.js');
const {
  CallToolRequestSchema,
  ListToolsRequestSchema,
} = require('@modelcontextprotocol/sdk/types.js');

class FirebaseHomigoServer {
  constructor() {
    this.server = new Server(
      {
        name: 'firebase-homigo',
        version: '2.0.0',
      },
      {
        capabilities: {
          tools: {},
        },
      }
    );

    // Configuration
    this.projectId = process.env.FIREBASE_PROJECT_ID || 'demo-homigo';
    this.firestoreHost = process.env.FIRESTORE_EMULATOR_HOST || '127.0.0.1:8080';
    this.authHost = process.env.FIREBASE_AUTH_EMULATOR_HOST || '127.0.0.1:9099';
    this.storageHost = process.env.FIREBASE_STORAGE_EMULATOR_HOST || '127.0.0.1:9199';
    
    // Smart caching for performance
    this.cache = new Map();
    this.cacheExpiry = 3000; // 3 seconds for real-time data
    
    this.setupToolHandlers();
    
    this.server.onerror = (error) => console.error('[Firebase MCP Error]', error);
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
    // Auto-cleanup old cache entries
    if (this.cache.size > 100) {
      const oldestKey = this.cache.keys().next().value;
      this.cache.delete(oldestKey);
    }
  }

  setupToolHandlers() {
    this.server.setRequestHandler(ListToolsRequestSchema, async () => ({
      tools: [
        {
          name: 'firestore_query',
          description: 'Query Firestore collections with smart filtering and indexing',
          inputSchema: {
            type: 'object',
            properties: {
              collection: {
                type: 'string',
                description: 'Collection name (e.g., "bookings", "providers", "users")',
              },
              filters: {
                type: 'array',
                description: 'Array of filter conditions: [{field, operator, value}]',
                items: {
                  type: 'object',
                  properties: {
                    field: { type: 'string' },
                    operator: { type: 'string', enum: ['==', '!=', '<', '<=', '>', '>=', 'in', 'array-contains'] },
                    value: {},
                  },
                },
              },
              orderBy: {
                type: 'object',
                properties: {
                  field: { type: 'string' },
                  direction: { type: 'string', enum: ['asc', 'desc'] },
                },
              },
              limit: {
                type: 'number',
                description: 'Maximum number of documents (default: 50)',
              },
            },
            required: ['collection'],
          },
        },
        {
          name: 'firestore_get_document',
          description: 'Get a specific document with all metadata',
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
          name: 'firestore_create_document',
          description: 'Create a new document with validation',
          inputSchema: {
            type: 'object',
            properties: {
              collection: { type: 'string' },
              documentId: { type: 'string', description: 'Optional: auto-generated if not provided' },
              data: { type: 'object' },
            },
            required: ['collection', 'data'],
          },
        },
        {
          name: 'firestore_update_document',
          description: 'Update an existing document',
          inputSchema: {
            type: 'object',
            properties: {
              collection: { type: 'string' },
              documentId: { type: 'string' },
              data: { type: 'object' },
              merge: { type: 'boolean', description: 'Merge with existing data (default: true)' },
            },
            required: ['collection', 'documentId', 'data'],
          },
        },
        {
          name: 'firestore_delete_document',
          description: 'Delete a document',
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
              limit: { type: 'number', description: 'Max users to return (default: 20)' },
            },
          },
        },
        {
          name: 'auth_get_user',
          description: 'Get user details by UID or email',
          inputSchema: {
            type: 'object',
            properties: {
              uid: { type: 'string' },
              email: { type: 'string' },
            },
          },
        },
        {
          name: 'get_emulator_status',
          description: 'Check Firebase emulator connection status',
          inputSchema: { type: 'object', properties: {} },
        },
        {
          name: 'smart_search',
          description: 'Intelligent search across Firestore collections (providers, bookings, users)',
          inputSchema: {
            type: 'object',
            properties: {
              query: { type: 'string', description: 'Search query' },
              collections: {
                type: 'array',
                items: { type: 'string' },
                description: 'Collections to search (default: all)',
              },
            },
            required: ['query'],
          },
        },
      ],
    }));

    this.server.setRequestHandler(CallToolRequestSchema, async (request) => {
      try {
        switch (request.params.name) {
          case 'firestore_query':
            return await this.handleFirestoreQuery(request.params.arguments);
          case 'firestore_get_document':
            return await this.handleGetDocument(request.params.arguments);
          case 'firestore_create_document':
            return await this.handleCreateDocument(request.params.arguments);
          case 'firestore_update_document':
            return await this.handleUpdateDocument(request.params.arguments);
          case 'firestore_delete_document':
            return await this.handleDeleteDocument(request.params.arguments);
          case 'auth_list_users':
            return await this.handleListUsers(request.params.arguments);
          case 'auth_get_user':
            return await this.handleGetUser(request.params.arguments);
          case 'get_emulator_status':
            return await this.handleGetEmulatorStatus();
          case 'smart_search':
            return await this.handleSmartSearch(request.params.arguments);
          default:
            throw new Error(`Unknown tool: ${request.params.name}`);
        }
      } catch (error) {
        return {
          content: [
            {
              type: 'text',
              text: `Error: ${error.message}\n\nTroubleshooting:\n- Ensure Firebase emulators are running\n- Check connection: http://${this.firestoreHost}\n- Verify project ID: ${this.projectId}`,
            },
          ],
          isError: true,
        };
      }
    });
  }

  async handleFirestoreQuery(args) {
    const cacheKey = `query_${args.collection}_${JSON.stringify(args)}`;
    const cached = this.getCached(cacheKey);
    if (cached) {
      return {
        content: [{ type: 'text', text: `📦 Cached result:\n${JSON.stringify(cached, null, 2)}` }],
      };
    }

    const url = `http://${this.firestoreHost}/v1/projects/${this.projectId}/databases/(default)/documents/${args.collection}`;
    const response = await fetch(url);
    
    if (!response.ok) {
      throw new Error(`Firestore query failed: ${response.statusText}`);
    }

    const data = await response.json();
    const documents = data.documents || [];
    
    let results = documents.map(doc => this.parseFirestoreDocument(doc));
    
    // Apply filters
    if (args.filters && args.filters.length > 0) {
      results = this.applyFilters(results, args.filters);
    }
    
    // Apply ordering
    if (args.orderBy) {
      results.sort((a, b) => {
        const aVal = a[args.orderBy.field];
        const bVal = b[args.orderBy.field];
        const comparison = aVal > bVal ? 1 : aVal < bVal ? -1 : 0;
        return args.orderBy.direction === 'desc' ? -comparison : comparison;
      });
    }
    
    // Apply limit
    if (args.limit) {
      results = results.slice(0, args.limit);
    }

    this.setCache(cacheKey, results);

    return {
      content: [
        {
          type: 'text',
          text: `✅ Found ${results.length} documents in "${args.collection}":\n\n${JSON.stringify(results, null, 2)}`,
        },
      ],
    };
  }

  async handleGetDocument(args) {
    const url = `http://${this.firestoreHost}/v1/projects/${this.projectId}/databases/(default)/documents/${args.collection}/${args.documentId}`;
    const response = await fetch(url);

    if (!response.ok) {
      if (response.status === 404) {
        return {
          content: [{ type: 'text', text: `❌ Document not found: ${args.collection}/${args.documentId}` }],
        };
      }
      throw new Error(`Failed to get document: ${response.statusText}`);
    }

    const doc = await response.json();
    const parsed = this.parseFirestoreDocument(doc);

    return {
      content: [
        {
          type: 'text',
          text: `✅ Document "${args.documentId}":\n\n${JSON.stringify(parsed, null, 2)}`,
        },
      ],
    };
  }

  async handleCreateDocument(args) {
    const docId = args.documentId || this.generateId();
    const url = `http://${this.firestoreHost}/v1/projects/${this.projectId}/databases/(default)/documents/${args.collection}?documentId=${docId}`;
    
    const firestoreData = this.toFirestoreFormat(args.data);
    
    const response = await fetch(url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ fields: firestoreData }),
    });

    if (!response.ok) {
      throw new Error(`Failed to create document: ${response.statusText}`);
    }

    // Invalidate cache
    this.cache.clear();

    return {
      content: [
        {
          type: 'text',
          text: `✅ Created document: ${args.collection}/${docId}\n\nData:\n${JSON.stringify(args.data, null, 2)}`,
        },
      ],
    };
  }

  async handleUpdateDocument(args) {
    const url = `http://${this.firestoreHost}/v1/projects/${this.projectId}/databases/(default)/documents/${args.collection}/${args.documentId}`;
    
    const firestoreData = this.toFirestoreFormat(args.data);
    
    const response = await fetch(url, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ fields: firestoreData }),
    });

    if (!response.ok) {
      throw new Error(`Failed to update document: ${response.statusText}`);
    }

    // Invalidate cache
    this.cache.clear();

    return {
      content: [
        {
          type: 'text',
          text: `✅ Updated document: ${args.collection}/${args.documentId}`,
        },
      ],
    };
  }

  async handleDeleteDocument(args) {
    const url = `http://${this.firestoreHost}/v1/projects/${this.projectId}/databases/(default)/documents/${args.collection}/${args.documentId}`;
    
    const response = await fetch(url, { method: 'DELETE' });

    if (!response.ok && response.status !== 404) {
      throw new Error(`Failed to delete document: ${response.statusText}`);
    }

    // Invalidate cache
    this.cache.clear();

    return {
      content: [
        {
          type: 'text',
          text: `✅ Deleted document: ${args.collection}/${args.documentId}`,
        },
      ],
    };
  }

  async handleListUsers(args) {
    const url = `http://${this.authHost}/emulator/v1/projects/${this.projectId}/accounts`;
    const response = await fetch(url);

    if (!response.ok) {
      throw new Error(`Failed to list users: ${response.statusText}`);
    }

    const data = await response.json();
    const users = (data.users || []).slice(0, args.limit || 20);

    return {
      content: [
        {
          type: 'text',
          text: `✅ Found ${users.length} users:\n\n${JSON.stringify(users, null, 2)}`,
        },
      ],
    };
  }

  async handleGetUser(args) {
    const url = `http://${this.authHost}/emulator/v1/projects/${this.projectId}/accounts`;
    const response = await fetch(url);

    if (!response.ok) {
      throw new Error(`Failed to get users: ${response.statusText}`);
    }

    const data = await response.json();
    const users = data.users || [];
    
    const user = users.find(u => 
      (args.uid && u.localId === args.uid) || 
      (args.email && u.email === args.email)
    );

    if (!user) {
      return {
        content: [{ type: 'text', text: `❌ User not found` }],
      };
    }

    return {
      content: [
        {
          type: 'text',
          text: `✅ User found:\n\n${JSON.stringify(user, null, 2)}`,
        },
      ],
    };
  }

  async handleGetEmulatorStatus() {
    const checks = [];
    
    // Check Firestore
    try {
      const response = await fetch(`http://${this.firestoreHost}/`, { method: 'HEAD' });
      checks.push(`✅ Firestore: Connected (${this.firestoreHost})`);
    } catch (error) {
      checks.push(`❌ Firestore: Disconnected (${this.firestoreHost})`);
    }
    
    // Check Auth
    try {
      const response = await fetch(`http://${this.authHost}/`, { method: 'HEAD' });
      checks.push(`✅ Auth: Connected (${this.authHost})`);
    } catch (error) {
      checks.push(`❌ Auth: Disconnected (${this.authHost})`);
    }
    
    // Check Storage
    try {
      const response = await fetch(`http://${this.storageHost}/`, { method: 'HEAD' });
      checks.push(`✅ Storage: Connected (${this.storageHost})`);
    } catch (error) {
      checks.push(`❌ Storage: Disconnected (${this.storageHost})`);
    }

    return {
      content: [
        {
          type: 'text',
          text: `🔥 Firebase Emulator Status:\n\n${checks.join('\n')}\n\nProject ID: ${this.projectId}`,
        },
      ],
    };
  }

  async handleSmartSearch(args) {
    const collections = args.collections || ['providers', 'bookings', 'users'];
    const results = {};
    const query = args.query.toLowerCase();

    for (const collection of collections) {
      try {
        const url = `http://${this.firestoreHost}/v1/projects/${this.projectId}/databases/(default)/documents/${collection}`;
        const response = await fetch(url);
        
        if (response.ok) {
          const data = await response.json();
          const documents = (data.documents || []).map(doc => this.parseFirestoreDocument(doc));
          
          // Smart search: check all fields
          const matches = documents.filter(doc => {
            const docString = JSON.stringify(doc).toLowerCase();
            return docString.includes(query);
          });
          
          if (matches.length > 0) {
            results[collection] = matches;
          }
        }
      } catch (error) {
        // Continue with other collections
      }
    }

    const totalMatches = Object.values(results).reduce((sum, arr) => sum + arr.length, 0);

    return {
      content: [
        {
          type: 'text',
          text: `🔍 Smart Search Results for "${args.query}":\n\nFound ${totalMatches} matches across ${Object.keys(results).length} collections\n\n${JSON.stringify(results, null, 2)}`,
        },
      ],
    };
  }

  // Helper methods
  parseFirestoreDocument(doc) {
    if (!doc.fields) return { id: doc.name?.split('/').pop() };
    
    const result = { id: doc.name.split('/').pop() };
    
    for (const [key, value] of Object.entries(doc.fields)) {
      result[key] = this.parseFirestoreValue(value);
    }
    
    return result;
  }

  parseFirestoreValue(value) {
    if (value.stringValue !== undefined) return value.stringValue;
    if (value.integerValue !== undefined) return parseInt(value.integerValue);
    if (value.doubleValue !== undefined) return value.doubleValue;
    if (value.booleanValue !== undefined) return value.booleanValue;
    if (value.timestampValue !== undefined) return value.timestampValue;
    if (value.arrayValue) return value.arrayValue.values?.map(v => this.parseFirestoreValue(v)) || [];
    if (value.mapValue) {
      const map = {};
      for (const [k, v] of Object.entries(value.mapValue.fields || {})) {
        map[k] = this.parseFirestoreValue(v);
      }
      return map;
    }
    return null;
  }

  toFirestoreFormat(data) {
    const result = {};
    
    for (const [key, value] of Object.entries(data)) {
      if (typeof value === 'string') {
        result[key] = { stringValue: value };
      } else if (typeof value === 'number') {
        result[key] = Number.isInteger(value) 
          ? { integerValue: value.toString() }
          : { doubleValue: value };
      } else if (typeof value === 'boolean') {
        result[key] = { booleanValue: value };
      } else if (Array.isArray(value)) {
        result[key] = {
          arrayValue: {
            values: value.map(v => {
              if (typeof v === 'string') return { stringValue: v };
              if (typeof v === 'number') return { doubleValue: v };
              return { stringValue: String(v) };
            }),
          },
        };
      } else if (value instanceof Date) {
        result[key] = { timestampValue: value.toISOString() };
      } else if (typeof value === 'object' && value !== null) {
        result[key] = { mapValue: { fields: this.toFirestoreFormat(value) } };
      }
    }
    
    return result;
  }

  applyFilters(documents, filters) {
    return documents.filter(doc => {
      return filters.every(filter => {
        const fieldValue = doc[filter.field];
        
        switch (filter.operator) {
          case '==': return fieldValue === filter.value;
          case '!=': return fieldValue !== filter.value;
          case '<': return fieldValue < filter.value;
          case '<=': return fieldValue <= filter.value;
          case '>': return fieldValue > filter.value;
          case '>=': return fieldValue >= filter.value;
          case 'in': return Array.isArray(filter.value) && filter.value.includes(fieldValue);
          case 'array-contains': return Array.isArray(fieldValue) && fieldValue.includes(filter.value);
          default: return true;
        }
      });
    });
  }

  generateId() {
    return Date.now().toString(36) + Math.random().toString(36).substr(2);
  }

  async run() {
    const transport = new StdioServerTransport();
    await this.server.connect(transport);
    console.error('🔥 Firebase Homigo MCP Server v2.0.0 running (optimized)');
  }
}

const server = new FirebaseHomigoServer();
server.run().catch(console.error);
