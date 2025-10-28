#!/usr/bin/env node

/**
 * Analytics MCP Server v2.0.0
 * Provides analytics and data tracking patterns
 */

const { Server } = require('@modelcontextprotocol/sdk/server/index.js');
const { StdioServerTransport } = require('@modelcontextprotocol/sdk/server/stdio.js');
const {
  CallToolRequestSchema,
  ListToolsRequestSchema,
} = require('@modelcontextprotocol/sdk/types.js');

class AnalyticsServer {
  constructor() {
    this.server = new Server(
      { name: 'analytics', version: '2.0.0' },
      { capabilities: { tools: {} } }
    );

    this.cache = new Map();
    this.cacheExpiry = 300000;
    this.setupToolHandlers();
    
    this.server.onerror = (error) => console.error('[MCP Error]', error);
    process.on('SIGINT', async () => {
      await this.server.close();
      process.exit(0);
    });
  }

  setupToolHandlers() {
    this.server.setRequestHandler(ListToolsRequestSchema, async () => ({
      tools: [
        {
          name: 'generate_analytics_code',
          description: 'Generate Firebase Analytics tracking code',
          inputSchema: {
            type: 'object',
            properties: {
              eventType: {
                type: 'string',
                enum: ['screen_view', 'user_action', 'purchase', 'sign_up', 'custom'],
                description: 'Type of analytics event',
              },
              eventName: {
                type: 'string',
                description: 'Custom event name',
              },
            },
            required: ['eventType'],
          },
        },
        {
          name: 'get_analytics_best_practices',
          description: 'Get analytics implementation best practices',
          inputSchema: {
            type: 'object',
            properties: {
              topic: {
                type: 'string',
                enum: ['event_naming', 'user_properties', 'conversion_tracking', 'privacy'],
                description: 'Best practices topic',
              },
            },
            required: ['topic'],
          },
        },
      ],
    }));

    this.server.setRequestHandler(CallToolRequestSchema, async (request) => {
      const { name, arguments: args } = request.params;
      try {
        switch (name) {
          case 'generate_analytics_code':
            return await this.generateAnalyticsCode(args);
          case 'get_analytics_best_practices':
            return await this.getAnalyticsBestPractices(args);
          default:
            throw new Error(`Unknown tool: ${name}`);
        }
      } catch (error) {
        return {
          content: [{ type: 'text', text: `Error: ${error.message}` }],
          isError: true,
        };
      }
    });
  }

  async generateAnalyticsCode(args) {
    const { eventType, eventName = 'custom_event' } = args;

    let code = `
import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  Future<void> track${eventType.charAt(0).toUpperCase() + eventType.slice(1)}() async {
    await _analytics.logEvent(
      name: '${eventName}',
      parameters: {
        'screen_name': 'HomeScreen',
        'user_id': 'user_123',
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    );
  }

  Future<void> setUserProperty(String name, String value) async {
    await _analytics.setUserProperty(name: name, value: value);
  }
}
`;

    return {
      content: [{ type: 'text', text: code }],
    };
  }

  async getAnalyticsBestPractices(args) {
    const { topic } = args;

    const practices = {
      event_naming: `
## Event Naming Best Practices

- Use snake_case: \`button_clicked\`, \`screen_viewed\`
- Be descriptive: \`checkout_completed\` not \`done\`
- Keep consistent across platforms
- Maximum 40 characters
- Use prefixes for grouping: \`booking_created\`, \`booking_cancelled\`
`,
      privacy: `
## Analytics Privacy Best Practices

- Get user consent before tracking
- Don't track PII (names, emails, etc.)
- Use anonymized user IDs
- Respect Do Not Track settings
- Provide opt-out mechanism
- Follow GDPR/CCPA guidelines
`,
    };

    return {
      content: [{ type: 'text', text: practices[topic] || 'Best practices not found' }],
    };
  }

  async run() {
    const transport = new StdioServerTransport();
    await this.server.connect(transport);
    console.error('Analytics MCP server running on stdio');
  }
}

const server = new AnalyticsServer();
server.run().catch(console.error);
